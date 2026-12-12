#!/bin/sh
# zedBSD-ports: upload a package and its SHA-256 to the release bucket.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: upload.sh FILE KEY SHA256 TOOL
#
# FILE (a package, PKGNAME.tar.gz) is put at KEY in the bucket, and
# FILE.sha256 ("<hex>  <name>", the format of sha256sum) beside it, at
# KEY.sha256.  SHA256 is the command that prints a file's SHA-256 (the
# digest is its first field, or the last of "SHA256 (file) = <hex>").
# TOOL is auto, curl or fetch.  curl is used from 7.75 (--aws-sigv4); fetch is
# the base system's (zedBSD), which sends a file with -T and signs it with
# -A s3.  auto prefers the base fetch on zedBSD when it can send a file,
# and curl everywhere else.
#
# The environment:
#
#   R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY   the credentials (required)
#   R2_ENDPOINT      the S3 endpoint of the account (default: the release
#                    account's)
#   R2_BUCKET        the bucket (default zedbsd-releases)
#   R2_PUBLIC_URL    only to print the URL the file will have
#   FETCH            the fetch command (default fetch), for the fetch tool
#   UPLOAD_DRY_RUN   yes: print what would be uploaded and run no network
#                    command (the credentials are not needed then)
#
# The secret key is kept off every command line.  For curl it is written to
# a configuration file (mode 600) that curl reads with -K, and the file is
# removed when the script ends.  For fetch it is put in the environment of
# the one fetch process (AWS_SECRET_ACCESS_KEY), which is read only by that
# process and its owner.  This script never prints it.
set -eu
file=$1 key=$2 sha256=$3 tool=${4:-auto}

: "${R2_ENDPOINT:=https://feed805b419c4c174a5118a4df81e2b6.r2.cloudflarestorage.com}"
: "${R2_BUCKET:=zedbsd-releases}"
: "${R2_PUBLIC_URL:=}"
: "${FETCH:=fetch}"
: "${UPLOAD_DRY_RUN:=no}"
endpoint=${R2_ENDPOINT%/}

umask 077
cfg=
cleanup() {
	[ -z "$cfg" ] || rm -f "$cfg"
}
trap cleanup EXIT
trap 'cleanup; exit 1' INT TERM

die() {
	echo "upload: $*" >&2
	exit 1
}

[ -f "$file" ] || die "no $file (make package first)"

# The SHA-256 of $1, in hex.
digest_of() {
	out=$($sha256 "$1") || die "cannot compute the SHA-256 of $1"
	set -- $out
	case $1 in
	[0-9a-fA-F]*)
		# "<hex>  <name>"
		if [ ${#1} -eq 64 ]; then
			echo "$1"
			return
		fi
		;;
	esac
	# "SHA256 (<name>) = <hex>"
	eval "last=\${$#}"
	[ ${#last} -eq 64 ] || die "unexpected output of $sha256"
	echo "$last"
}

# The name of the file at the end of KEY.
name=${key##*/}
digest=$(digest_of "$file")
sumline="$digest  $name"
size=$(wc -c < "$file" | tr -d ' ')

# Whether curl exists and is 7.75 or later (--aws-sigv4).
curl_ok() {
	command -v curl > /dev/null 2>&1 || return 1
	version=$(curl --version | sed -n '1s/^curl \([0-9]*\)\.\([0-9]*\).*/\1 \2/p')
	set -- $version
	[ $# -eq 2 ] || return 1
	[ "$1" -gt 7 ] || { [ "$1" -eq 7 ] && [ "$2" -ge 75 ]; }
}

# Whether the fetch command can send a file: its usage text names -T.
fetch_ok() {
	command -v ${FETCH%% *} > /dev/null 2>&1 || return 1
	text=$($FETCH 2>&1 < /dev/null || true)
	case $text in
	*"-T file"*) return 0 ;;
	esac
	return 1
}

# Which tool puts the files.
select_tool() {
	case $tool in
	auto)
		if [ "$(uname -s)" = zedBSD ] && fetch_ok; then
			echo fetch
		elif curl_ok; then
			echo curl
		elif [ "$(uname -s)" = zedBSD ]; then
			die "this system's fetch cannot send a file, and curl 7.75 or later is not installed"
		else
			die "curl 7.75 or later is needed"
		fi
		;;
	curl)
		curl_ok || die "curl 7.75 or later is needed"
		echo curl
		;;
	fetch)
		fetch_ok || die "$FETCH cannot send a file (no -T); use a newer fetch or curl"
		echo fetch
		;;
	*)
		die "UPLOAD_TOOL is auto, curl or fetch, not $tool"
		;;
	esac
}

# A tool puts the file $1 at the key $2 (upload_curl, upload_fetch).
upload_curl() {
	curl --fail --silent --show-error --aws-sigv4 "aws:amz:auto:s3" \
		-K "$cfg" -T "$1" "$endpoint/$R2_BUCKET/$2"
}

# fetch reads the credentials from its environment only.  They are assigned
# in a subshell by the shell, so they are never in an argument list (an
# "env NAME=value" would show them to ps).  The region of an R2 bucket is
# auto.
upload_fetch() {
	(
		AWS_ACCESS_KEY_ID=$R2_ACCESS_KEY_ID
		AWS_SECRET_ACCESS_KEY=$R2_SECRET_ACCESS_KEY
		export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
		unset AWS_SESSION_TOKEN
		exec $FETCH -q -T "$1" -A s3:auto "$endpoint/$R2_BUCKET/$2"
	)
}

if [ "$UPLOAD_DRY_RUN" != yes ]; then
	[ -n "${R2_ACCESS_KEY_ID:-}" ] && [ -n "${R2_SECRET_ACCESS_KEY:-}" ] ||
		die "set R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY"
fi

use=$(select_tool)

echo "===> Upload $name to $R2_BUCKET"
echo "     endpoint: $endpoint"
echo "     tool:     $use"
echo "     $key  ($size bytes)"
echo "     $key.sha256  ($sumline)"
if [ -n "$R2_PUBLIC_URL" ]; then
	echo "     url:      ${R2_PUBLIC_URL%/}/$key"
fi

if [ "$UPLOAD_DRY_RUN" = yes ]; then
	echo "===> Dry run: nothing was uploaded"
	exit 0
fi

# The credentials go to curl in a file, not in its arguments.
if [ "$use" = curl ]; then
	case $R2_ACCESS_KEY_ID$R2_SECRET_ACCESS_KEY in
	*[\"\\]* | *'
'*) die "the credentials hold a quote, a backslash or a newline" ;;
	esac
	cfg=$(mktemp "${TMPDIR:-/tmp}/zports-upload.XXXXXX") || die "cannot make a temporary file"
	printf 'user = "%s:%s"\n' "$R2_ACCESS_KEY_ID" "$R2_SECRET_ACCESS_KEY" > "$cfg"
fi

sumfile="$file.sha256"
printf '%s\n' "$sumline" > "$sumfile.tmp"
mv "$sumfile.tmp" "$sumfile"

upload_$use "$file" "$key"
upload_$use "$sumfile" "$key.sha256"
echo "===> Uploaded $key"
