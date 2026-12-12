#!/bin/sh
# zedBSD-ports: install the ports a port depends on.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: depends.sh [-t] PORTSDIR LOCALBASE DESTDIR [FILE:ORIGIN...]
#
# Each FILE:ORIGIN names a file (absolute, or relative to LOCALBASE) and
# the port that installs it; the port is built and installed (make install
# in PORTSDIR/ORIGIN) when DESTDIR has no such file.
#
# -t is for a cross build (Mk/host.mk): a FILE in a bin or sbin directory is
# a program the build runs, and is the host's (Mk/scripts/hosttool.sh finds
# it on PATH; nothing is built or installed for it, and a missing one stops
# the build with a message).  Any other FILE is a library for zedBSD, built
# and installed into DESTDIR as usual, by a make that is a cross make too:
# when ZEDBSD_CROSS_ENV or ZEDBSD_CROSS_TRIPLE is set, it is told the cross
# settings of Mk/host.mk and CROSS_DEPENDS_ROOT.
#
# The port is built in a work directory of its own under
# ZPORTS_DEPENDS_TMPDIR (default TMPDIR, or /tmp), which is removed once it is
# installed: installing writes the system and runs as root, and a root
# build in the tree's own work directory would leave directories there
# that the builder (who runs make) cannot write.
#
# The port is made in a clean environment (PATH, HOME and TMPDIR only):
# the variables given on the command line of the port that needs it
# (DISTFILES=..., say) are that port's, and make passes them on in
# MAKEFLAGS and in the environment, where they would reach the other
# port's make too.  Settings for every port belong in local.mk.
set -eu
hosttools=no
if [ "${1:-}" = -t ]; then
	hosttools=yes
	shift
fi
portsdir=$1 localbase=$2 destdir=$3
shift 3

# Runs make in a clean environment: PATH, HOME and TMPDIR, and in a cross
# build the settings that make it one.
clean_make() {
	set -- PATH="$PATH" HOME="${HOME:-/}" TMPDIR="$tmpdir" "$@"
	if [ -n "${ZEDBSD_CROSS_ENV:-}${ZEDBSD_CROSS_TRIPLE:-}" ]; then
		for name in ZEDBSD_CROSS_ENV ZEDBSD_CROSS_TRIPLE ZEDBSD_CROSS_SYSROOT \
		    ZEDBSD_CROSS_CMAKE_TOOLCHAIN ZEDBSD_CROSS_AUTOCONF_CACHE CROSS_DEPENDS_ROOT \
		    CC CXX LD AR RANLIB NM OBJCOPY OBJDUMP STRIP READELF; do
			eval "value=\${$name:-}"
			[ -z "$value" ] || set -- "$name=$value" "$@"
		done
	fi
	env -i "$@"
}

for dependency in "$@"; do
	file=${dependency%%:*}
	origin=${dependency#*:}
	if [ $hosttools = yes ]; then
		case $file in
		bin/*|sbin/*|*/bin/*|*/sbin/*)
			tool=${file##*/}
			if ! path=$("$(dirname "$0")/hosttool.sh" "$tool"); then
				echo "depends: a cross build needs $tool (of $origin) on the host's PATH; install it with the host's package manager (the port is built for zedBSD, not for the host)" >&2
				exit 1
			fi
			echo "===> $tool: $path (the host's)"
			continue ;;
		esac
	fi
	case $file in /*) ;; *) file=$localbase/$file ;; esac
	[ -e "$destdir$file" ] && continue
	[ -f "$portsdir/$origin/Makefile" ] || { echo "depends: no port $origin" >&2; exit 1; }
	echo "===> Installing $origin for $file"
	tmpdir=${ZPORTS_DEPENDS_TMPDIR:-${TMPDIR:-/tmp}}
	mkdir -p "$tmpdir"
	work=$(mktemp -d "$tmpdir/zports-depends.XXXXXX")
	if ! clean_make \
		make -C "$portsdir/$origin" DESTDIR="$destdir" WRKDIRPREFIX="$work" \
		LOCALBASE="$localbase" PREFIX="$localbase" install; then
		echo "depends: $origin failed; its work directory is $work" >&2
		exit 1
	fi
	rm -rf "$work"
done
