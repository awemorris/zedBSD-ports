#!/bin/sh
# zedBSD-ports: the pax(1) the framework uses, on a host that has tar.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: hostpax.sh -w [-d] [-x ustar] [-o KEYWORD=VALUE[,...]]... [-f ARCHIVE] [FILE...]
#        hostpax.sh -r [-f ARCHIVE]
#
# The ways Mk/port.mk, Mk/scripts/package.sh and Mk/scripts/extract.sh call
# pax: -w writes a ustar archive of the files to ARCHIVE or the standard
# output; -r reads an archive (ARCHIVE or the standard input) into the
# current directory.  Anything else is an error: this is not a pax.
#
# -w takes what the base system's pax(1) takes, so that a package is the
# same command on either:
#   -d   a directory is written as that entry only, nothing under it; with
#        no FILE the names are read from the standard input, one per line,
#        and written in that order (as pax does).
#   -o   uid=N, gid=N, uname=NAME, gname=NAME: the owner of every member.  A
#        name is taken with the ID of its kind (GNU tar sets them together);
#        an ID alone leaves the name field empty.
# With neither -d nor -o the files (default .) are owned by root (numeric)
# and in name order, so that a package does not carry the builder's user and
# is the same each time.
set -eu

mode= archive= nodescend= uid= gid= uname= gname=

# Takes the keywords of one -o, separated by commas.
owner_keywords() {
	rest=$1
	while [ -n "$rest" ]; do
		keyword=${rest%%,*}
		case $rest in
		*,*) rest=${rest#*,} ;;
		*) rest= ;;
		esac
		case $keyword in
		uid=?*) uid=${keyword#uid=} ;;
		gid=?*) gid=${keyword#gid=} ;;
		uname=?*) uname=${keyword#uname=} ;;
		gname=?*) gname=${keyword#gname=} ;;
		*) echo "hostpax: unsupported -o keyword: $keyword" >&2; exit 2 ;;
		esac
	done
}

while [ $# -gt 0 ]; do
	case $1 in
	-w|-r) mode=$1 ;;
	-d) nodescend=yes ;;
	-x) shift; [ "${1:-}" = ustar ] || { echo "hostpax: only -x ustar" >&2; exit 2; } ;;
	-f) shift; archive=${1:?hostpax: -f needs a file} ;;
	-o) shift; owner_keywords "${1:?hostpax: -o needs keyword=value}" ;;
	--) shift; break ;;
	-*) echo "hostpax: unsupported option $1" >&2; exit 2 ;;
	*) break ;;
	esac
	shift
done
[ -n "$mode" ] || { echo "hostpax: -w or -r" >&2; exit 2; }
if [ "$mode" = -r ] && { [ -n "$nodescend" ] || [ -n "$uid$gid$uname$gname" ]; }; then
	echo "hostpax: -d and -o are for -w" >&2
	exit 2
fi

if tar --version 2> /dev/null | grep -q 'GNU tar'; then
	gnu=yes
else
	gnu=
fi

# What the owner of every member is: root and 0 unless -o said otherwise.
# GNU tar's --owner is NAME:ID, or an ID alone (the name field is then
# empty); with no name given at all the IDs are written numerically.
ownerargs=
if [ -n "$gnu" ]; then
	[ -n "$uname" ] && [ -z "$uid" ] && { echo "hostpax: -o uname needs uid" >&2; exit 2; }
	[ -n "$gname" ] && [ -z "$gid" ] && { echo "hostpax: -o gname needs gid" >&2; exit 2; }
	if [ -z "$uid$gid$uname$gname" ]; then
		ownerargs='--owner=0 --group=0 --numeric-owner --sort=name'
	else
		ownerargs="--owner=${uname:+$uname:}${uid:-0} --group=${gname:+$gname:}${gid:-0}"
		[ -n "$uname$gname" ] || ownerargs="$ownerargs --numeric-owner"
	fi
else
	if [ -z "$uid$gid$uname$gname" ]; then
		ownerargs='--uid 0 --gid 0 --numeric-owner'
	else
		ownerargs="--uid ${uid:-0} --gid ${gid:-0}"
		[ -z "$uname" ] || ownerargs="$ownerargs --uname $uname"
		[ -z "$gname" ] || ownerargs="$ownerargs --gname $gname"
	fi
fi

case $mode in
-w)
	if [ -n "$nodescend" ]; then
		# No descent: tar takes the names as they are; with no FILE they
		# are the lines of the standard input.  -sort=name would reorder them.
		ownerargs=${ownerargs% --sort=name}
		if [ -n "$gnu" ]; then
			norecurse=--no-recursion
		else
			norecurse=-n
		fi
		if [ $# -gt 0 ]; then
			# shellcheck disable=SC2086
			tar --format=ustar $norecurse $ownerargs -cf "${archive:--}" "$@"
		else
			# shellcheck disable=SC2086
			tar --format=ustar $norecurse $ownerargs -T - -cf "${archive:--}"
		fi
	else
		[ $# -gt 0 ] || set -- .
		# shellcheck disable=SC2086
		tar --format=ustar $ownerargs -cf "${archive:--}" "$@"
	fi ;;
-r)
	tar -xf "${archive:--}" ;;
esac
