#!/bin/sh
# zedBSD-ports: editors/emacs: the build step.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: build.sh native|cross WRKSRC HOSTDIR MAKE JOBS LIBDIR CC_FOR_BUILD
#
# The Lisp files are byte-compiled by an emacs that runs during the build.
# A native build uses the one it makes.  A cross build cannot run that one, so
# it builds an emacs for the host in HOSTDIR from the same source (configured
# the same way, with its default dump), builds the target's C programs, puts
# the host's make-docfile and make-fingerprint in place of the target's (they
# run during the build as well), and has the Lisp compiled by the host's emacs
# (EMACS=).  The configure step of the port has run in WRKSRC already.
set -eu
mode=$1 wrksrc=$2 hostdir=$3 make=$4 jobs=$5 libdir=$6 cc_for_build=$7

# The make of the port may be inside another make: leave its job control and
# command-line variables out of the upstream builds.
unset MAKEFLAGS MFLAGS MAKELEVEL MAKEOVERRIDES || true
run_make() {
	"$make" "$@"
}

if [ "$mode" = native ]; then
	cd "$wrksrc"
	run_make -j"$jobs" LIBS_TERMCAP=-lcurses LDFLAGS="-L$libdir -Wl,--allow-multiple-definition"
	exit 0
fi

# The emacs for the host.  Its own compiler and flags, not the target's.
if [ ! -f "$hostdir/.zedbsd-host-emacs" ]; then
	mkdir -p "$hostdir"
	(
		cd "$hostdir"
		env -u CC -u CXX -u CFLAGS -u CPPFLAGS -u LDFLAGS -u LD -u AR -u RANLIB \
			-u NM -u STRIP -u CONFIG_SITE -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR \
			CC="$cc_for_build" \
			sh "$wrksrc/configure" --without-all --without-x --with-x-toolkit=no \
			--without-gnutls --without-xml2 --without-zlib --without-sqlite3 \
			--without-lcms2 --without-webp --without-modules \
			--without-native-compilation --without-compress-install
		env -u CC -u CXX -u CFLAGS -u CPPFLAGS -u LDFLAGS \
			"$make" -j"$jobs"
	)
	touch "$hostdir/.zedbsd-host-emacs"
fi

cd "$wrksrc"
run_make -j"$jobs" lib lib-src
cp -f "$hostdir/lib-src/make-docfile" lib-src/make-docfile
cp -f "$hostdir/lib-src/make-fingerprint" lib-src/make-fingerprint
run_make -j"$jobs" actual-all LIBS_TERMCAP=-lcurses \
	LDFLAGS="-L$libdir -Wl,--allow-multiple-definition" EMACS="$hostdir/src/emacs"
