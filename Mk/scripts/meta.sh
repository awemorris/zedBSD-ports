#!/bin/sh
# zedBSD-ports: write a package's +META.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: meta.sh OUTPUT STAGEDIR PORTSDIR MAKE NAME PKGNAME ORIGIN ARCH ABI
#                PREFIX COMMENT WWW LICENSE [FILE:ORIGIN...]
#
# +META is a list of key=value lines, one key per line, in this order:
#
#	name       the port's name (PORTNAME)
#	version    DISTVERSION, then _REVISION when the revision is not 0
#	           (PKGNAME without the name and its hyphen)
#	origin     GENRE/NAME of the port
#	arch       the machine the package is made for (uname -m)
#	abi        zedbsd:MAJOR, the major number of the system's release
#	prefix     where the files are installed
#	comment    one line about the port
#	www        its home
#	license    the SPDX expression
#	depends    the names of the packages it needs to run, separated by
#	           spaces: each FILE:ORIGIN given (LIB_DEPENDS and
#	           RUN_DEPENDS) is replaced by the PORTNAME of its port
#	flatsize   the bytes of the regular files under PREFIX in the stage
#
# A value does not contain a newline.  The name of a dependency is asked
# of the port itself (make show-portname in PORTSDIR/ORIGIN, with MAKE).
set -eu
output=$1 stagedir=$2 portsdir=$3 make=$4 name=$5 pkgname=$6 origin=$7
arch=$8 abi=$9
shift 9
prefix=$1 comment=$2 www=$3 license=$4
shift 4

newline='
'

put() {
	case $2 in
	*"$newline"*)
		echo "meta: $origin: the value of $1 has a newline" >&2
		exit 1 ;;
	esac
	printf '%s=%s\n' "$1" "$2"
}

# The names of the ports needed, once each, in the order given.
depends=
for dependency in "$@"; do
	dep_origin=${dependency#*:}
	[ -f "$portsdir/$dep_origin/Makefile" ] || {
		echo "meta: $origin: no port $dep_origin" >&2
		exit 1
	}
	dep_name=$(env -i PATH="$PATH" HOME="${HOME:-/}" \
		"$make" -s --no-print-directory -C "$portsdir/$dep_origin" show-portname)
	[ -n "$dep_name" ] || {
		echo "meta: $origin: $dep_origin has no name" >&2
		exit 1
	}
	case " $depends " in
	*" $dep_name "*) ;;
	*) depends="${depends:+$depends }$dep_name" ;;
	esac
done

flatsize=0
if [ -d "$stagedir$prefix" ]; then
	flatsize=$(find "$stagedir$prefix" -type f -print | while read -r file; do
		wc -c < "$file"
	done | awk '{ n += $1 } END { print n + 0 }')
fi

version=${pkgname#"$name"-}

{
	put name "$name"
	put version "$version"
	put origin "$origin"
	put arch "$arch"
	put abi "$abi"
	put prefix "$prefix"
	put comment "$comment"
	put www "$www"
	put license "$license"
	put depends "$depends"
	put flatsize "$flatsize"
} > "$output.tmp"
mv -f "$output.tmp" "$output"
