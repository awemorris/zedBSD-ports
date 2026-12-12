#!/bin/sh
# zedBSD-ports: the pax(1) the framework uses, on a host that has tar.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: hostpax.sh -w [-x ustar] [-f ARCHIVE] [FILE...]
#        hostpax.sh -r [-f ARCHIVE]
#
# The two ways Mk/port.mk and Mk/scripts/extract.sh call pax: -w writes a
# ustar archive of the files (default .) to ARCHIVE or the standard output,
# owned by root and in name order so that a package does not carry the
# builder's user and is the same each time; -r reads an archive (ARCHIVE or
# the standard input) into the current directory.  Anything else is an
# error: this is not a pax.
set -eu

mode= archive=
while [ $# -gt 0 ]; do
	case $1 in
	-w|-r) mode=$1 ;;
	-x) shift; [ "${1:-}" = ustar ] || { echo "hostpax: only -x ustar" >&2; exit 2; } ;;
	-f) shift; archive=${1:?hostpax: -f needs a file} ;;
	--) shift; break ;;
	-*) echo "hostpax: unsupported option $1" >&2; exit 2 ;;
	*) break ;;
	esac
	shift
done
[ -n "$mode" ] || { echo "hostpax: -w or -r" >&2; exit 2; }

if tar --version 2> /dev/null | grep -q 'GNU tar'; then
	owner='--owner=0 --group=0 --numeric-owner --sort=name'
else
	owner='--uid 0 --gid 0 --numeric-owner'
fi

case $mode in
-w)
	[ $# -gt 0 ] || set -- .
	# shellcheck disable=SC2086
	tar --format=ustar $owner -cf "${archive:--}" "$@" ;;
-r)
	tar -xf "${archive:--}" ;;
esac
