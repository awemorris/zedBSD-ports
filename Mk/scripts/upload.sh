#!/bin/sh
# zedBSD-ports: upload a package and its SHA-256 to the release bucket.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: upload.sh FILE KEY SHA256 TOOL META
#
# FILE (a package, PKGNAME.tar.gz) is put at KEY in the bucket, and
# FILE.sha256 ("<hex>  <name>", the format of sha256sum) beside it, at
# KEY.sha256.  Then the line of this package in the index of the packages
# (INDEX, in the same directory of the bucket as KEY) is replaced or added;
# META is the package's +META file, from which the line is made (see
# below).  SHA256 is the command that prints a file's SHA-256 (the
# digest is its first field, or the last of "SHA256 (file) = <hex>").
# TOOL is auto, curl or fetch.  curl is used from 7.75 (--aws-sigv4); fetch is
# the base system's (zedBSD), which sends a file with -T and signs it with
# -A s3.  auto prefers the base fetch on zedBSD when it can send a file,
# and curl everywhere else.
#
# The index is a text file, one line per package, sorted by name:
#
#   name|version|origin|comment|depends|file|size|sha256|abi
#
# (file is the package's file name, size and sha256 are of that file, and
# depends is the names separated by spaces).  With INDEX_BASE_ABI=yes the
# line has a tenth field, the base-abi of +META (empty when +META has none):
#
#   name|version|origin|comment|depends|file|size|sha256|abi|base-abi
#
# Leave it off (the default) until a zedBSD release whose pkg accepts an
# INDEX line of more than nine fields is out and the systems that matter have
# upgraded to it: an older pkg requires exactly nine fields and refuses the
# whole INDEX at the first line of ten.  Lines of other packages are kept as
# they are, so an INDEX of nine- and ten-field lines is fine for the newer
# pkg.  With it off, a line has exactly nine fields.
#
# The index is read with a signed GET, the line is replaced (or added), and
# it is put back only if nobody else changed it meanwhile: with If-Match:
# <the ETag that was read>, or, when there was no index, If-None-Match: *.
# When the store answers 412
# (Precondition Failed) the cycle is run again, up to 5 times.  The
# packages of other names are not touched, and no file is deleted.  The
# fetch tool needs -H and -D for this.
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
#   INDEX_BASE_ABI   yes: add the tenth field (base-abi) to the line of the
#                    index (default no: nine fields)
#
# The secret key is kept off every command line.  For curl it is written to
# a configuration file (mode 600) that curl reads with -K, and the file is
# removed when the script ends.  For fetch it is put in the environment of
# the one fetch process (AWS_SECRET_ACCESS_KEY), which is read only by that
# process and its owner.  This script never prints it.
set -eu
file=$1 key=$2 sha256=$3 tool=${4:-auto} meta=${5:-}

: "${R2_ENDPOINT:=https://feed805b419c4c174a5118a4df81e2b6.r2.cloudflarestorage.com}"
: "${R2_BUCKET:=zedbsd-releases}"
: "${R2_PUBLIC_URL:=}"
: "${FETCH:=fetch}"
: "${UPLOAD_DRY_RUN:=no}"
: "${INDEX_BASE_ABI:=no}"
endpoint=${R2_ENDPOINT%/}

umask 077
# tmp is a directory of this script's own (the credentials file for curl,
# and the files of the index); it is removed when the script ends.
tmp=
cfg=
cleanup() {
	[ -z "$tmp" ] || rm -rf "$tmp"
}
trap cleanup EXIT
trap 'cleanup; exit 1' INT TERM

die() {
	echo "upload: $*" >&2
	exit 1
}

[ -f "$file" ] || die "no $file (make package first)"
[ -n "$meta" ] && [ -f "$meta" ] || die "no +META file (make package first)"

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

# The value of the key $1 of +META.
meta_value() {
	sed -n "s/^$1=//p" "$meta" | sed -n 1p
}

# The line of this package in the index.  A value does not hold the
# separator, so the comment (free text) has "|" turned into "/" and its
# line ends dropped; the others must not hold one.
pname=$(meta_value name)
pversion=$(meta_value version)
porigin=$(meta_value origin)
pdepends=$(meta_value depends)
pabi=$(meta_value abi)
pcomment=$(meta_value comment)
pbase_abi=$(meta_value base-abi)
pcomment=$(printf '%s' "$pcomment" | tr '\r\n' '  ' | sed 's/|/\//g')
[ -n "$pname" ] && [ -n "$pversion" ] && [ -n "$pabi" ] ||
	die "$meta has no name, version or abi"
case $pname$pversion$porigin$pdepends$pabi in
*'|'*) die "$meta: name, version, origin, depends and abi must not hold a '|'" ;;
esac
index_line="$pname|$pversion|$porigin|$pcomment|$pdepends|$name|$size|$digest|$pabi"
# The tenth field only when asked for (see above); empty when +META has no
# base-abi, otherwise a positive integer.
case $INDEX_BASE_ABI in
yes)
	case $pbase_abi in
	'') ;;
	*[!0-9]* | 0*) die "$meta: base-abi '$pbase_abi' is not a positive integer" ;;
	esac
	index_line="$index_line|$pbase_abi"
	;;
no) ;;
*) die "INDEX_BASE_ABI is yes or no, not '$INDEX_BASE_ABI'" ;;
esac
case $key in
*/*) index_key=${key%/*}/INDEX ;;
*) index_key=INDEX ;;
esac

# Whether curl exists and is 7.75 or later (--aws-sigv4).
curl_ok() {
	command -v curl > /dev/null 2>&1 || return 1
	version=$(curl --version | sed -n '1s/^curl \([0-9]*\)\.\([0-9]*\).*/\1 \2/p')
	set -- $version
	[ $# -eq 2 ] || return 1
	[ "$1" -gt 7 ] || { [ "$1" -eq 7 ] && [ "$2" -ge 75 ]; }
}

# Whether the fetch command can send a file and keep the response head and
# add a request header (the index needs them): its usage text names -T,
# -D and -H.
fetch_ok() {
	command -v ${FETCH%% *} > /dev/null 2>&1 || return 1
	text=$($FETCH 2>&1 < /dev/null || true)
	case $text in *"-T file"*) ;; *) return 1 ;; esac
	case $text in *"-D "*) ;; *) return 1 ;; esac
	case $text in *"-H "*) ;; *) return 1 ;; esac
	return 0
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
			die "this system's fetch lacks -T, -D or -H, and curl 7.75 or later is not installed"
		else
			die "curl 7.75 or later is needed"
		fi
		;;
	curl)
		curl_ok || die "curl 7.75 or later is needed"
		echo curl
		;;
	fetch)
		fetch_ok || die "$FETCH lacks -T, -D or -H (needed to send a file and update the index); use a newer fetch or curl"
		echo fetch
		;;
	*)
		die "UPLOAD_TOOL is auto, curl or fetch, not $tool"
		;;
	esac
}

# The transfers.  Each runs a request and leaves the status in $status.
#
#   upload_PUT FILE KEY            put a file
#   index_get_TOOL KEY HEAD BODY   a signed GET: the response head and body
#                                  go to the files
#   index_put_TOOL FILE KEY HEAD CONDITION
#                                  a PUT with the header CONDITION; the
#                                  response head goes to HEAD, its body to
#                                  $tmp/response

# The status of the last response in the head file $1 (a 100 Continue or a
# redirect comes first).
head_status() {
	tr -d '\r' < "$1" | awk '/^HTTP\// { s = $2 } END { print s }'
}

# The ETag of the last response in the head file $1, as it was sent.
head_etag() {
	tr -d '\r' < "$1" | awk '
		/^HTTP\// { v = "" }
		tolower($1) == "etag:" { v = $0; sub(/^[^:]*:[ \t]*/, "", v) }
		END { print v }'
}

upload_curl() {
	curl --fail --silent --show-error --aws-sigv4 "aws:amz:auto:s3" \
		-K "$cfg" -T "$1" "$endpoint/$R2_BUCKET/$2"
}

index_get_curl() {
	status=$(curl --silent --show-error --aws-sigv4 "aws:amz:auto:s3" \
		-K "$cfg" -D "$2" -o "$3" -w '%{http_code}' \
		"$endpoint/$R2_BUCKET/$1") || die "cannot read $1"
}

index_put_curl() {
	status=$(curl --silent --show-error --aws-sigv4 "aws:amz:auto:s3" \
		-K "$cfg" -T "$1" -H "$4" -D "$3" -o "$tmp/response" -w '%{http_code}' \
		"$endpoint/$R2_BUCKET/$2") || die "cannot put $2"
}

# fetch reads the credentials from its environment only.  They are assigned
# in a subshell by the shell, so they are never in an argument list (an
# "env NAME=value" would show them to ps).  The region of an R2 bucket is
# auto.
run_fetch() {
	(
		AWS_ACCESS_KEY_ID=$R2_ACCESS_KEY_ID
		AWS_SECRET_ACCESS_KEY=$R2_SECRET_ACCESS_KEY
		export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
		unset AWS_SESSION_TOKEN
		exec $FETCH "$@"
	)
}

upload_fetch() {
	run_fetch -q -T "$1" -A s3:auto "$endpoint/$R2_BUCKET/$2"
}

# fetch exits non-zero for a status other than 2xx, so the status is read
# from the head it writes.  A 404 (no index yet) is expected, and fetch
# complains of it on stderr: that is kept in a file and shown only for an
# unexpected status or no status at all.
index_get_fetch() {
	: > "$3"
	run_fetch -q -A s3:auto -D "$2" -o "$3" "$endpoint/$R2_BUCKET/$1" \
		> /dev/null 2> "$tmp/get.err" || true
	status=$(head_status "$2")
	case $status in
	200 | 404) ;;
	*) cat "$tmp/get.err" >&2 ;;
	esac
	[ -n "$status" ] || die "cannot read $1"
}

index_put_fetch() {
	: > "$tmp/response"
	run_fetch -q -T "$1" -A s3:auto -H "$4" -D "$3" \
		"$endpoint/$R2_BUCKET/$2" > "$tmp/response" || true
	status=$(head_status "$3")
	[ -n "$status" ] || die "cannot put $2"
}

# The index is read, this package's line replaced (or added; one line per
# name, sorted by name), and put back only if nobody changed it since it was
# read.
update_index() {
	attempt=0
	while [ $attempt -lt 5 ]; do
		attempt=$((attempt + 1))
		index_get_$use "$index_key" "$tmp/get.head" "$tmp/index.old"
		case $status in
		200)
			etag=$(head_etag "$tmp/get.head")
			[ -n "$etag" ] || die "the store sent no ETag for $index_key"
			condition="If-Match: $etag"
			;;
		404)
			: > "$tmp/index.old"
			condition="If-None-Match: *"
			;;
		*)
			die "cannot read $index_key: status $status"
			;;
		esac
		{
			awk -F'|' -v n="$pname" 'NF && $1 != n' "$tmp/index.old"
			printf '%s\n' "$index_line"
		} | LC_ALL=C sort -u -t '|' -k1,1 > "$tmp/index.new"
		index_put_$use "$tmp/index.new" "$index_key" "$tmp/put.head" "$condition"
		case $status in
		200 | 201 | 204)
			echo "===> Updated $index_key ($(wc -l < "$tmp/index.new" | tr -d ' ') packages)"
			return 0
			;;
		412)
			echo "     $index_key changed meanwhile (attempt $attempt of 5)" >&2
			;;
		*)
			die "cannot put $index_key: status $status $(tr '\r\n' '  ' < "$tmp/response" | cut -c1-300)"
			;;
		esac
	done
	die "$index_key kept changing; run make upload again (the package itself is uploaded)"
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
echo "     $index_key  <- $index_line"
if [ -n "$R2_PUBLIC_URL" ]; then
	echo "     url:      ${R2_PUBLIC_URL%/}/$key"
fi

if [ "$UPLOAD_DRY_RUN" = yes ]; then
	echo "     then $index_key would be read, this line replaced or added (sorted by name),"
	echo "     and put back with If-Match: <its ETag> (or If-None-Match: * when it is absent),"
	echo "     read again on status 412, up to 5 times"
	echo "===> Dry run: nothing was uploaded"
	exit 0
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/zports-upload.XXXXXX") || die "cannot make a temporary directory"

# The credentials go to curl in a file, not in its arguments.
if [ "$use" = curl ]; then
	case $R2_ACCESS_KEY_ID$R2_SECRET_ACCESS_KEY in
	*[\"\\]* | *'
'*) die "the credentials hold a quote, a backslash or a newline" ;;
	esac
	cfg=$tmp/curl.cfg
	printf 'user = "%s:%s"\n' "$R2_ACCESS_KEY_ID" "$R2_SECRET_ACCESS_KEY" > "$cfg"
fi

sumfile="$file.sha256"
printf '%s\n' "$sumline" > "$sumfile.tmp"
mv "$sumfile.tmp" "$sumfile"

upload_$use "$file" "$key"
upload_$use "$sumfile" "$key.sha256"
echo "===> Uploaded $key"
update_index
