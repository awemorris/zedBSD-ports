#!/bin/sh
# zedBSD-ports: install the ports a port depends on.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: depends.sh PORTSDIR LOCALBASE DESTDIR [FILE:ORIGIN...]
#
# Each FILE:ORIGIN names a file (absolute, or relative to LOCALBASE) and
# the port that installs it; the port is built and installed (make install
# in PORTSDIR/ORIGIN) when DESTDIR has no such file.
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
	make -C "$portsdir/$origin" DESTDIR="$destdir" install
done
