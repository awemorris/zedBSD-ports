#!/bin/sh
# zedBSD-ports: lang/python3: the Python of the build machine.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: hostpython.sh WRKSRC HOSTDIR MAKE JOBS CC_FOR_BUILD
#
# A cross build of CPython needs a Python of the same version to run during
# the build (--with-build-python); the python3 of the build machine is not
# that.  It is built from the same source for the build machine and installed
# in HOSTDIR/install, never into the build machine's own /usr.
set -eu
wrksrc=$1 hostdir=$2 make=$3 jobs=$4 cc_for_build=$5

unset MAKEFLAGS MFLAGS MAKELEVEL MAKEOVERRIDES || true

[ ! -f "$hostdir/.zedbsd-host-python" ] || exit 0

mkdir -p "$hostdir/build"
(
	cd "$hostdir/build"
	env -u CC -u CXX -u CFLAGS -u CPPFLAGS -u LDFLAGS -u LD -u AR -u RANLIB \
		-u NM -u STRIP -u READELF -u CONFIG_SITE \
		-u PKG_CONFIG_PATH -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR \
		CC="$cc_for_build" \
		sh "$wrksrc/configure" --prefix="$hostdir/install" --without-ensurepip
	env -u CC -u CXX -u CFLAGS -u CPPFLAGS -u LDFLAGS \
		"$make" -j"$jobs"
	env -u CC -u CXX -u CFLAGS -u CPPFLAGS -u LDFLAGS \
		"$make" install
)
touch "$hostdir/.zedbsd-host-python"
