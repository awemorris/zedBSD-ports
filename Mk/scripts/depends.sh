#!/bin/sh
# zedBSD-ports: install the ports a port depends on.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: depends.sh PORTSDIR LOCALBASE DESTDIR [FILE:ORIGIN...]
#
# Each FILE:ORIGIN names a file (absolute, or relative to LOCALBASE) and
# the port that installs it; the port is built and installed (make install
# in PORTSDIR/ORIGIN) when DESTDIR has no such file.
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
portsdir=$1 localbase=$2 destdir=$3
shift 3
for dependency in "$@"; do
	file=${dependency%%:*}
	origin=${dependency#*:}
	case $file in /*) ;; *) file=$localbase/$file ;; esac
	[ -e "$destdir$file" ] && continue
	[ -f "$portsdir/$origin/Makefile" ] || { echo "depends: no port $origin" >&2; exit 1; }
	echo "===> Installing $origin for $file"
	tmpdir=${ZPORTS_DEPENDS_TMPDIR:-${TMPDIR:-/tmp}}
	mkdir -p "$tmpdir"
	work=$(mktemp -d "$tmpdir/zports-depends.XXXXXX")
	if ! env -i PATH="$PATH" HOME="${HOME:-/}" TMPDIR="$tmpdir" \
		make -C "$portsdir/$origin" DESTDIR="$destdir" WRKDIRPREFIX="$work" \
		LOCALBASE="$localbase" PREFIX="$localbase" install; then
		echo "depends: $origin failed; its work directory is $work" >&2
		exit 1
	fi
	rm -rf "$work"
done
