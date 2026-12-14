#!/bin/sh
# zedBSD-ports: install a port's stage into DESTDIR, or remove it again.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: install.sh install|uninstall DESTDIR PKG_DBDIR NAME PKGNAME ORIGIN
#                   STAGEDIR MANIFEST META SHA256
#
# The record of an installed port is DESTDIR/PKG_DBDIR/NAME, the same
# files the package tool writes:
#
#	+META       the package's description (Mk/scripts/meta.sh)
#	+MANIFEST   the stage's manifest (Mk/scripts/stage.sh)
#	+DIRS       the directories the install created, which uninstall
#	            removes when they are empty
#	+SOURCE     ports:ORIGIN
#	+DEPENDS    the names of the packages it needs, one per line (the
#	            depends of +META)
#
# install refuses a file that is already there unless FORCE=yes; uninstall
# refuses while another installed port depends on this one, and leaves a
# file whose contents changed since the install.
set -eu
# The directories this makes (and the record's files) have the modes every
# builder gets, as the stage does; a file keeps the stage's mode (cp -p).
umask 022
mode=$1 destdir=$2 dbdir=$3 name=$4 pkgname=$5 origin=$6 stagedir=$7 manifest=$8
meta=$9
shift 9
sha256=$1

db=$destdir$dbdir/$name

# The value of a key of a +META file.
meta_get() {
	sed -n "s/^$2=//p" "$1" | head -n 1
}

# Writing the running system is the administrator's.
if [ -z "$destdir" ] && [ "$(id -u)" != 0 ]; then
	echo "$origin: $mode writes the system: run it as root (su, or sudo make $mode)" >&2
	exit 1
fi

case $mode in
install)
	if [ -d "$db" ]; then
		echo "$origin: $name-$(meta_get "$db/+META" version) is installed; make reinstall, or make uninstall first" >&2
		exit 1
	fi
	# Each file must be new, unless FORCE=yes.
	conflicts=$(cut -f 2 "$manifest" | while read -r path; do
		if [ -e "$destdir$path" ] || [ -h "$destdir$path" ]; then
			owner=$(grep -l "	$path	" "$destdir$dbdir"/*/+MANIFEST 2>/dev/null | head -n 1 || :)
			echo "$path${owner:+ (installed by $(basename "$(dirname "$owner")"))}"
		fi
	done)
	if [ -n "$conflicts" ] && [ "${FORCE:-}" != yes ]; then
		echo "$origin: these files are already there (FORCE=yes replaces them):" >&2
		echo "$conflicts" >&2
		exit 1
	fi
	# The directories the install creates, outermost first.
	dirs=$(cd "$stagedir" && find . -type d -print | sed 's|^\.||' | sort | while read -r dir; do
		[ -n "$dir" ] && [ ! -d "$destdir$dir" ] && echo "$dir"
	done || :)
	echo "===> Installing $pkgname into ${destdir:-/}"
	# (zedBSD's mkdir -p / fails with EINVAL, so / is not made.)
	[ -z "$destdir" ] || mkdir -p "$destdir"
	# File by file from the manifest (the base system's pax -rw takes no
	# list on its standard input): a file with its mode, a link as a link.
	while IFS='	' read -r type path value digest; do
		target=$destdir$path
		mkdir -p "$(dirname "$target")"
		case $type in
		f) rm -f "$target"; cp -p "$stagedir$path" "$target" ;;
		l) rm -f "$target"; ln -s "$value" "$target" ;;
		esac
		# The stage is the builder's; what root installs is root's.
		[ "$(id -u)" != 0 ] || chown -h 0:0 "$target"
	done < "$manifest"
	# The package's empty directories (a directory only holds files above).
	for dir in $dirs; do
		mkdir -p "$destdir$dir"
	done
	# The record's own directories that are new (PKG_DBDIR and its
	# parents), so that uninstall takes them away with the last port.
	dir=$dbdir
	while [ -n "$dir" ] && [ "$dir" != / ] && [ ! -d "$destdir$dir" ]; do
		dirs="$dirs $dir"
		dir=$(dirname "$dir")
	done
	mkdir -p "$db"
	cp "$manifest" "$db/+MANIFEST"
	printf '%s\n' $dirs | sort > "$db/+DIRS"
	cp "$meta" "$db/+META"
	echo "ports:$origin" > "$db/+SOURCE"
	: > "$db/+DEPENDS"
	for dependency in $(meta_get "$meta" depends); do
		echo "$dependency" >> "$db/+DEPENDS"
	done
	;;
uninstall)
	[ -d "$db" ] || { echo "$origin: not installed in ${destdir:-/}" >&2; exit 1; }
	users=$(grep -lx "$name" "$destdir$dbdir"/*/+DEPENDS 2>/dev/null || :)
	if [ -n "$users" ]; then
		echo "$origin: needed by $(for u in $users; do basename "$(dirname "$u")"; done | tr '\n' ' ')" >&2
		exit 1
	fi
	echo "===> Removing $name-$(meta_get "$db/+META" version) from ${destdir:-/}"
	kept=0
	while IFS='	' read -r type path value digest; do
		target=$destdir$path
		case $type in
		l)
			[ -h "$target" ] && rm -f "$target" ;;
		f)
			[ -e "$target" ] || continue
			if [ "$($sha256 "$target" | awk '{ print $1 }')" = "$digest" ]; then
				rm -f "$target"
			else
				echo "$origin: $path changed since the install; left in place" >&2
				kept=$((kept + 1))
			fi ;;
		esac
	done < "$db/+MANIFEST"
	dirsfile=$(mktemp)
	cp "$db/+DIRS" "$dirsfile"
	rm -rf "$db"
	# The directories it created, innermost first, when they are empty
	# (PKG_DBDIR among them when this was the last port).
	sort -r "$dirsfile" | while read -r dir; do
		[ -n "$dir" ] && rmdir "$destdir$dir" 2>/dev/null || :
	done
	rm -f "$dirsfile"
	[ "$kept" = 0 ] || echo "$origin: $kept changed files were left" >&2
	;;
*)
	echo "install.sh: unknown mode $mode" >&2
	exit 2 ;;
esac
