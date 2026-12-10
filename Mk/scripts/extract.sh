#!/bin/sh
# zedBSD-ports: extract the distfiles of a port into its work directory.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: extract.sh WRKDIR DISTDIR PAX BOOTSTRAPDIR CC TOOLDIR FILE...
#
# The base system reads ustar with pax(1) and has no gzip; a .tar.gz is
# expanded with zports-gunzip, which Mk/bootstrap holds the source of and
# which is compiled once (into TOOLDIR) with the base
# system's zlib interface.  A .tar.xz or .tar.bz2 needs the port
# archivers/xz or archivers/bzip2.
set -eu
wrkdir=$1 distdir=$2 pax=$3 bootstrap=$4 cc=$5 tooldir=$6
shift 6

gunzip_tool() {
	tool=${ZPORTS_GUNZIP:-$tooldir/zports-gunzip}
	if [ ! -x "$tool" ] || [ "$bootstrap/zports-gunzip.c" -nt "$tool" ]; then
		mkdir -p "$tooldir"
		echo "===> Building $tool" >&2
		$cc -O2 -I/usr/include/compat/zlib -o "$tool.tmp" "$bootstrap/zports-gunzip.c" \
			-L/lib -l:libz-compat.so >&2
		mv -f "$tool.tmp" "$tool"
	fi
	echo "$tool"
}

# Expands $1 with the command $2... into a plain tar in WRKDIR and reads
# it with pax: through a file, not a pipe, so that a failed expansion
# stops the port (sh has no pipefail).
expand_and_read() {
	path=$1
	shift
	"$@" < "$path" > "$wrkdir/.distfile.tar"
	(cd "$wrkdir" && $pax -r -f .distfile.tar)
	rm -f "$wrkdir/.distfile.tar"
}

for file in "$@"; do
	path=$distdir/$file
	echo "===> Extracting $file"
	case $file in
	*.tar)
		(cd "$wrkdir" && $pax -r -f "$path") ;;
	*.tar.gz|*.tgz)
		tool=$(gunzip_tool)
		expand_and_read "$path" "$tool" ;;
	*.tar.xz|*.txz)
		command -v xz > /dev/null || { echo "extract: $file needs xz (archivers/xz)" >&2; exit 1; }
		expand_and_read "$path" xz -dc ;;
	*.tar.bz2|*.tbz)
		command -v bzip2 > /dev/null || { echo "extract: $file needs bzip2 (archivers/bzip2)" >&2; exit 1; }
		expand_and_read "$path" bzip2 -dc ;;
	*)
		cp "$path" "$wrkdir/" ;;
	esac
done
