#!/bin/sh
# zedBSD-ports: extract the distfiles of a port into its work directory.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: extract.sh WRKDIR DISTDIR PAX BOOTSTRAPDIR CC TOOLDIR FILE...
#
# The base system has tar(1) and gzip(1) (since 2026-12, plan/ws418 p002):
# a .tar or .tar.gz is read with tar, which recognises gzip data itself.
# A system older than that has neither; there a .tar is read with pax(1)
# and a .tar.gz is expanded with zports-gunzip, which Mk/bootstrap holds
# the source of and which is compiled once (into TOOLDIR) with the base
# system's zlib interface.  That fallback is kept until a release with the
# base gzip has shipped (plan/ws418 p004).
#
# A .tar.xz or .tar.bz2 needs xz or bzip2 (archivers/xz, archivers/bzip2;
# Mk/port.mk installs them first, as the port's EXTRACT_DEPENDS).
set -eu
wrkdir=$1 distdir=$2 pax=$3 bootstrap=$4 cc=$5 tooldir=$6
shift 6

# ZPORTS_NO_BASE_TAR=yes takes the older system's way on any system.
if [ "${ZPORTS_NO_BASE_TAR:-}" != yes ] && command -v tar > /dev/null; then
	base_tar=yes
else
	base_tar=no
fi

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

# Reads a plain tar archive $1 into WRKDIR.
read_tar() {
	if [ $base_tar = yes ]; then
		(cd "$wrkdir" && tar -xf "$1")
	else
		(cd "$wrkdir" && $pax -r -f "$1")
	fi
}

# Puts back the modification times the file system lost.  On zedBSD's UFS
# (2026-12, plan/ws418 p004) a file written and then given its time with
# utimes() can have its time replaced by the time of the write a moment
# later (the first files made in a new directory), so a tree from tar has
# some files newer than the archive says.  make then takes them for edited
# sources: an autoconf tree wants to run aclocal and automake.  The files
# newer than STAMP (made before the extraction) are extracted again into a
# directory of /tmp (tmpfs keeps the times), and each takes its time from
# that copy with touch -r.  $1 is the plain or gzip tar to read them from.
restore_mtimes() {
	archive=$1
	sync
	(cd "$wrkdir" && find . -type f -newer "$stamp" ! -name .distfile.tar ! -name .mtime-list | sed 's|^\./||') \
		> "$wrkdir/.mtime-list"
	if [ -s "$wrkdir/.mtime-list" ]; then
		reference=$(mktemp -d /tmp/zports-mtime.XXXXXX)
		# shellcheck disable=SC2046
		(cd "$reference" && tar -xf "$archive" $(cat "$wrkdir/.mtime-list"))
		count=0
		while read -r file; do
			[ -f "$reference/$file" ] || continue
			touch -r "$reference/$file" "$wrkdir/$file"
			count=$((count + 1))
		done < "$wrkdir/.mtime-list"
		rm -rf "$reference"
		echo "===> Restored the time of $count files"
	fi
	rm -f "$wrkdir/.mtime-list"
}

# Expands $1 with the command $2... into a plain tar in WRKDIR and reads
# it: through a file, not a pipe, so that a failed expansion stops the
# port (sh has no pipefail).
expand_and_read() {
	path=$1
	shift
	"$@" < "$path" > "$wrkdir/.distfile.tar"
	read_tar "$wrkdir/.distfile.tar"
	[ $base_tar = no ] || restore_mtimes "$wrkdir/.distfile.tar"
	rm -f "$wrkdir/.distfile.tar"
}

# Older than every file the extraction writes (find -newer is strict).
stamp=$wrkdir/.extract-stamp
touch "$stamp"
sleep 1

for file in "$@"; do
	path=$distdir/$file
	case $path in /*) ;; *) path=$(pwd)/$path ;; esac
	echo "===> Extracting $file"
	case $file in
	*.tar)
		read_tar "$path"
		[ $base_tar = no ] || restore_mtimes "$path" ;;
	*.tar.gz|*.tgz)
		if [ $base_tar = yes ]; then
			(cd "$wrkdir" && tar -xzf "$path")
			restore_mtimes "$path"
		elif command -v gzip > /dev/null; then
			expand_and_read "$path" gzip -dc
		else
			expand_and_read "$path" "$(gunzip_tool)"
		fi ;;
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
rm -f "$stamp"
