# zedBSD-ports: devel/gperf
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU gperf, the perfect hash function generator.  The ports that build
# with it (fontconfig, for one) run it while they build.  It is C++, so it
# links the LLVM C++ library (devel/libcxx).

PORTNAME = gperf
DISTVERSION = 3.3
COMMENT = Perfect hash function generator
WWW = https://www.gnu.org/software/gperf/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/gperf/ https://ftpmirror.gnu.org/gperf/

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libc++.so.1:devel/libcxx

# What the driver of the cross toolchain does not do by itself: find the C++
# headers and the runtime of devel/libcxx, which are in the directory of the
# libraries the build is given, and link them.  (On zedBSD the configuration
# file of clang++ does this.)
# (ZPORTS_CROSS and CROSS_DEPENDS_ROOT are known only after Mk/port.mk is
# read, so these are expanded later.)
CXXDEPS = $(CROSS_DEPENDS_ROOT)$(LOCALBASE)
CONFIGURE_ENV = $(if $(ZPORTS_CROSS),CXXFLAGS='-O2 -isystem $(CXXDEPS)/include/c++/v1')
# (Its own Makefile sets LIBS, so the runtime is linked through LDFLAGS.)
LDFLAGS = $(if $(ZPORTS_CROSS),-lc++ -lc++abi -lunwind)

# The info manual's directory file, which a later install would overwrite.
STAGE_REMOVE = share/info/dir

include ../../Mk/port.mk
