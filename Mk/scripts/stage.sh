#!/bin/sh
# zedBSD-ports: finish a port's stage and write its manifest.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh STAGEDIR PREFIX SHA256 MANIFEST LICENSE_FILE WRKSRC NAME
#                 DISTVERSION LICENSE WWW [PATTERN...]
#
# The paths under STAGEDIR/PREFIX that match a PATTERN are dropped, the
# license files and +LICENSE index are put in PREFIX/share/licenses/NAME,
# and a file outside PREFIX stops the port (a port installs under PREFIX
# only).  The manifest has one line per file:
#
#	f<TAB>PATH<TAB>MODE<TAB>SHA256      a regular file
#	l<TAB>PATH<TAB>TARGET               a symbolic link
#
# PATH absolute (without DESTDIR), MODE octal.
set -eu
# The license directory and files are made with the modes every builder gets.
umask 022
stagedir=$1 prefix=$2 sha256=$3 manifest=$4 license_file=$5 wrksrc=$6 name=$7
distversion=$8 license=$9
shift 9
www=$1
shift

newline='
'
tab='	'

check_value() {
	case $2 in
	*"$newline"*)
		echo "stage: $name: the value of $1 has a newline" >&2
		exit 1 ;;
	*"$tab"*)
		echo "stage: $name: the value of $1 has a tab" >&2
		exit 1 ;;
	esac
	if [ "$(printf '%s' "$2" | LC_ALL=C tr -d '\001-\037\177')" != "$2" ]; then
		echo "stage: $name: the value of $1 has a control character" >&2
		exit 1
	fi
}

put() {
	check_value "$1" "$2"
	printf '%s=%s\n' "$1" "$2"
}

if [ -z "$(printf '%s' "$name" | tr -d ' ')" ]; then
	echo "stage: NAME is empty" >&2
	exit 1
fi
case $name in
*/* | . | ..)
	echo "stage: $name: invalid NAME" >&2
	exit 1 ;;
esac
if [ -z "$(printf '%s' "$license" | tr -d ' ')" ]; then
	echo "stage: $name: LICENSE is empty" >&2
	exit 1
fi

check_value name "$name"
check_value version "$distversion"
check_value license "$license"
check_value www "$www"
check_value LICENSE_FILE "$license_file"

root=$stagedir$prefix
[ -d "$root" ] || { echo "stage: nothing was installed under $prefix" >&2; exit 1; }

for pattern in "$@"; do
	# The pattern is matched by the shell, in PREFIX.
	(cd "$root" && for path in $pattern; do
		[ -e "$path" ] || [ -h "$path" ] || continue
		echo "===> Dropping $prefix/$path"
		rm -rf "./$path"
	done)
done

# LICENSE_FILE may name several files (words, relative to WRKSRC).  Every
# port gets its license directory and +LICENSE index, even when files is
# empty.
files=
for file in $license_file; do
	base=${file##*/}
	case $base in
	"" | . | .. | +LICENSE | */* | *" "*)
		echo "stage: $name: invalid license file name '$file'" >&2
		exit 1 ;;
	esac
	case " $files " in
	*" $base "*)
		echo "stage: two license files are named $base" >&2
		exit 1 ;;
	esac
	files=${files:+$files }$base
done

mkdir -p "$root/share/licenses/$name"
for file in $license_file; do
	cp "$wrksrc/$file" "$root/share/licenses/$name/"
done

index=$root/share/licenses/$name/+LICENSE
{
	put name "$name"
	[ -z "$distversion" ] || put version "$distversion"
	put license "$license"
	[ -z "$www" ] || put www "$www"
	put files "$files"
} > "$index.tmp"
mv -f "$index.tmp" "$index"

outside=$(cd "$stagedir" && find . ! -type d -print | while read -r path; do
	case ${path#.} in "$prefix"/*) ;; *) echo "${path#.}" ;; esac
done)
[ -z "$outside" ] || { echo "stage: outside $prefix: $outside" >&2; exit 1; }

: > "$manifest.tmp"
(cd "$stagedir" && find ".$prefix" ! -type d -print) | sort | while read -r path; do
	abs=${path#.}
	if [ -h "$stagedir$abs" ]; then
		printf 'l\t%s\t%s\n' "$abs" "$(readlink "$stagedir$abs")"
	else
		mode=$(ls -l "$stagedir$abs" | awk '{ print $1 }')
		digest=$($sha256 "$stagedir$abs" | awk '{ print $1 }')
		printf 'f\t%s\t%s\t%s\n' "$abs" "$mode" "$digest"
	fi
done >> "$manifest.tmp"
mv -f "$manifest.tmp" "$manifest"
echo "===> $(wc -l < "$manifest" | tr -d ' ') files in $manifest"
