#!/bin/sh
# zedBSD-ports: write a package's +META.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: meta.sh OUTPUT STAGEDIR PORTSDIR MAKE NAME PKGNAME ORIGIN ARCH ABI
#                ABIINCLUDE PREFIX COMMENT WWW LICENSE [FILE:ORIGIN...]
#
# +META is a list of key=value lines, one key per line, in this order:
#
#	name       the port's name (PORTNAME)
#	version    DISTVERSION, then _REVISION when the revision is not 0
#	           (PKGNAME without the name and its hyphen)
#	origin     GENRE/NAME of the port
#	arch       the machine the package is made for (uname -m)
#	abi        zedbsd:MAJOR, the major number of the system's release
#	base-abi   N, the base ABI version of the system the package was built
#	           against: KERN_ABI_VERSION in uapi/abi.h (or sys/abi.h) under
#	           ABIINCLUDE (the sysroot's usr/include; the system's own in a
#	           native build).  The key is left out when neither file exists;
#	           a file whose value is not a positive integer stops the build.  The
#	           package manager refuses a package whose base-abi is greater
#	           than the base's own (unless forced).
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
abiinclude=$1
shift
prefix=$1 comment=$2 www=$3 license=$4
shift 4

newline='
'

# The base ABI version, or nothing when there is no header.  The value is
# defined in uapi/abi.h; sys/abi.h includes it (an older sysroot defines it in
# sys/abi.h itself).  The first of the files that defines it is read.
base_abi=
found=
if [ -n "$abiinclude" ]; then
	for header in "$abiinclude/uapi/abi.h" "$abiinclude/sys/abi.h"; do
		[ -f "$header" ] || continue
		found=$header
		grep -q '^#[ 	]*define[ 	][ 	]*KERN_ABI_VERSION\([ 	]\|$\)' "$header" || continue
		base_abi=$(sed -n 's/^#[ 	]*define[ 	][ 	]*KERN_ABI_VERSION[ 	][ 	]*\([0-9][0-9]*\)[ 	]*\(\/\*.*\)\{0,1\}$/\1/p' \
			"$header")
		found=$header
		break
	done
	if [ -n "$found" ]; then
		case $base_abi in
		"" | *"$newline"* | 0 | 0[0-9]*)
			echo "meta: $origin: $found: KERN_ABI_VERSION is not a positive integer (or is not defined)" >&2
			exit 1 ;;
		esac
	fi
fi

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
	[ -z "$base_abi" ] || put base-abi "$base_abi"
	put prefix "$prefix"
	put comment "$comment"
	put www "$www"
	put license "$license"
	put depends "$depends"
	put flatsize "$flatsize"
} > "$output.tmp"
mv -f "$output.tmp" "$output"
