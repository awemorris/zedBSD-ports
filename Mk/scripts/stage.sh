#!/bin/sh
# zedBSD-ports: finish a port's stage and write its manifest.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh STAGEDIR PREFIX SHA256 MANIFEST LICENSE_FILE WRKSRC NAME [PATTERN...]
#
# The paths under STAGEDIR/PREFIX that match a PATTERN are dropped, the
# license file is put in PREFIX/share/licenses/NAME, and a file outside
# PREFIX stops the port (a port installs under PREFIX only).  The
# manifest has one line per file:
#
#	f<TAB>PATH<TAB>MODE<TAB>SHA256      a regular file
#	l<TAB>PATH<TAB>TARGET               a symbolic link
#
# PATH absolute (without DESTDIR), MODE octal.
set -eu
# The license directory and files are made with the modes every builder gets.
umask 022
stagedir=$1 prefix=$2 sha256=$3 manifest=$4 license_file=$5 wrksrc=$6 name=$7
shift 7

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

# LICENSE_FILE may name several files (words, relative to WRKSRC).
if [ -n "$license_file" ]; then
	mkdir -p "$root/share/licenses/$name"
	for file in $license_file; do
		cp "$wrksrc/$file" "$root/share/licenses/$name/"
	done
fi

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
