#!/bin/sh
# zedBSD-ports: install a port's stage into DESTDIR, or remove it again.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: install.sh install|uninstall DESTDIR PKG_DBDIR NAME PKGNAME ORIGIN
#                   STAGEDIR MANIFEST LICENSE SHA256 PAX DEPENDS
#
# The record of an installed port is DESTDIR/PKG_DBDIR/NAME:
#
#	+MANIFEST   the stage's manifest (Mk/scripts/stage.sh)
#	+DIRS       the directories the install created, which uninstall
#	            removes when they are empty
#	+VERSION +ORIGIN +LICENSE
#	+DEPENDS    the origins of the ports it needs, one per line
#
# install refuses a file that is already there unless FORCE=yes; uninstall
# refuses while another installed port depends on this one, and leaves a
# file whose contents changed since the install.
set -eu
mode=$1 destdir=$2 dbdir=$3 name=$4 pkgname=$5 origin=$6 stagedir=$7 manifest=$8
license=$9
shift 9
sha256=$1 pax=$2 depends=$3

db=$destdir$dbdir/$name

# Writing the running system is the administrator's.
if [ -z "$destdir" ] && [ "$(id -u)" != 0 ]; then
	echo "$origin: $mode writes the system: run it as root (su, or sudo make $mode)" >&2
	exit 1
fi

case $mode in
install)
	if [ -d "$db" ]; then
		echo "$origin: $(cat "$db/+VERSION") is installed; make reinstall, or make uninstall first" >&2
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
	mkdir -p "${destdir:-/}"
	(cd "$stagedir" && cut -f 2 "$manifest" | sed 's|^|.|' | $pax -rw -pe "${destdir:-/}")
	mkdir -p "$db"
	cp "$manifest" "$db/+MANIFEST"
	printf '%s\n' $dirs > "$db/+DIRS"
	echo "$pkgname" > "$db/+VERSION"
	echo "$origin" > "$db/+ORIGIN"
	echo "$license" > "$db/+LICENSE"
	: > "$db/+DEPENDS"
	for dependency in $depends; do
		echo "${dependency#*:}" >> "$db/+DEPENDS"
	done
	;;
uninstall)
	[ -d "$db" ] || { echo "$origin: not installed in ${destdir:-/}" >&2; exit 1; }
	users=$(grep -lx "$origin" "$destdir$dbdir"/*/+DEPENDS 2>/dev/null || :)
	if [ -n "$users" ]; then
		echo "$origin: needed by $(for u in $users; do basename "$(dirname "$u")"; done | tr '\n' ' ')" >&2
		exit 1
	fi
	echo "===> Removing $(cat "$db/+VERSION") from ${destdir:-/}"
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
	# The directories it created, innermost first, when they are empty.
	sort -r "$db/+DIRS" | while read -r dir; do
		[ -n "$dir" ] && rmdir "$destdir$dir" 2>/dev/null || :
	done
	rm -rf "$db"
	rmdir "$destdir$dbdir" 2>/dev/null || :
	[ "$kept" = 0 ] || echo "$origin: $kept changed files were left" >&2
	;;
*)
	echo "install.sh: unknown mode $mode" >&2
	exit 2 ;;
esac
