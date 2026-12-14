# zedBSD-ports: www/chromium
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Chromium, with the zedBSD patches: its own Ozone platform for the Keiland
# desktop, ANGLE on the system's Vulkan, and no services zedBSD lacks (D-Bus,
# udev, GTK and the like).  The browser is in PREFIX/lib/chromium, and
# PREFIX/bin/chromium is the script that starts it (files/chromium.sh.in).
#
# The browser is far too large to build on zedBSD itself.  It is built on
# another system for zedBSD (see "Cross building" in the README):
#
#	make ZEDBSD_CROSS_ENV=.../environment.sh package
#
# Two ways give the same package, chosen by CHROMIUM_FROM_CACHE:
#
#   yes (default)  The tree built before, kept in the release bucket as
#                  zedbsd-chromium-VERSION-PATCHLEVEL-ARCH-rN.tar.gz, is the
#                  only distfile (about 160 MiB).  It holds stage/usr/lib/chromium,
#                  made for /usr/lib, which the stage moves to PREFIX/lib, and
#                  src/LICENSE.  Nothing is built and no patch is applied
#                  (they are in that tree already).  Each upload of the
#                  cache has a new revision in its name (-rN) and an
#                  asset is never replaced: CHROMIUM_CACHE_REV and
#                  distinfo name the one this port uses.
#   no             The source tarball (4 GiB) is fetched, patched and built
#                  with GN and Ninja (files/build.sh).  It takes hours and
#                  tens of GiB of disk.  Use MAKE_JOBS=N for the number of
#                  jobs (the default of the tree is 1).  The work directory
#                  differs from the cache's: make clean when changing.
#
# The cache is made by the build, so the order of a release is: build with
# CHROMIUM_FROM_CACHE=no, put the stage's tree in the bucket's cache, and
# use the default afterward.
#
# A cross build uses the GN the source tarball carries (a Linux x86_64
# program) and the host's Ninja and Python.  A native build on zedBSD runs the
# cache path as it is; the native source build uses gn and ninja from
# PATH, a clang in LOCALBASE/bin, and the base system's libraries and is
# written but not run.
#
# chrome links the C++ runtime statically, so it needs only libkeiland.so,
# libvulkan.so, libwayland-client.so and libc.so of the base system (BASE_DEPENDS).
# It needs no libc++.so.1.  Should it be linked to the shared runtime, that
# dependency becomes a LIB_DEPENDS on devel/libcxx, the port of the runtime.

PORTNAME = chromium
DISTVERSION = 158.0.8127.65
PORTREVISION = 1
COMMENT = Chromium web browser for the Keiland desktop
WWW = https://www.chromium.org/
# Chromium's own files are BSD-3-Clause (LICENSE).  The program also holds
# third-party code under other terms (third_party/*/LICENSE and
# README.chromium of the source): FFmpeg is LGPL-2.1-or-later, and the rest
# is permissive (Apache-2.0, MIT, ISC, Zlib, OFL-1.1) or MPL-2.0.
LICENSE = BSD-3-Clause AND LGPL-2.1-or-later AND MPL-2.0 AND Apache-2.0 AND MIT AND ISC AND Zlib AND OFL-1.1
LICENSE_FILE = LICENSE

ONLY_FOR_ARCHS = x86_64 aarch64 riscv64

# The patches' level: the cache asset is made from this tree and these
# patches.  Raise it when a patch changes (and PORTREVISION too).
CHROMIUM_PATCH_LEVEL = zedbsd2
CHROMIUM_FROM_CACHE ?= yes

# The cache holds one tree for each architecture, named by the zedBSD tree's
# word for it (ARCHITECTURE: x86_64, arm64, riscv64), which is not ARCH's
# (aarch64 is arm64 there), and by a revision.  The x86_64 cache has its
# revision in the name; the arm64 and riscv64 caches are, for now, only under
# the older names without one (a revision that is empty leaves out "-rN"),
# which the next upload of them replaces: distinfo is checked against the
# bytes of the day, so give them a revision and a distinfo line the same day.
CHROMIUM_CACHE_ARCH_x86_64 = x86_64
CHROMIUM_CACHE_ARCH_aarch64 = arm64
CHROMIUM_CACHE_ARCH_riscv64 = riscv64
CHROMIUM_CACHE_REV_x86_64 = 1
CHROMIUM_CACHE_REV_aarch64 =
CHROMIUM_CACHE_REV_riscv64 =
CHROMIUM_CACHE_ARCH = $(CHROMIUM_CACHE_ARCH_$(ARCH))
CHROMIUM_CACHE_REV = $(CHROMIUM_CACHE_REV_$(ARCH))
CHROMIUM_CACHE_DISTFILE = zedbsd-chromium-$(DISTVERSION)-$(CHROMIUM_PATCH_LEVEL)-$(CHROMIUM_CACHE_ARCH)$(if $(CHROMIUM_CACHE_REV),-r$(CHROMIUM_CACHE_REV)).tar.gz
CHROMIUM_SOURCE_DISTFILE = chromium-$(DISTVERSION).tar.xz

ifeq ($(CHROMIUM_FROM_CACHE),yes)
DISTFILES = $(CHROMIUM_CACHE_DISTFILE)
MASTER_SITES = https://pub-963f6fc4b65f454bbbe43eb2389d3a1b.r2.dev/cache/
# The cache has its own top directory names: stage/ and src/.
WRKSRC = $(WRKDIR)/src
# The extraction makes WRKDIR/stage; the package's stage is another directory.
STAGEDIR = $(WRKDIR)/destdir
PATCHES =
BUILD_CMD = @:
STAGE_CMD = sh '$(FILESDIR)/stage.sh' cache '$(WRKDIR)' '$(STAGEDIR)$(PREFIX)' \
	'$(PREFIX)' '$(FILESDIR)'
else
DISTFILES = $(CHROMIUM_SOURCE_DISTFILE)
MASTER_SITES = https://commondatastorage.googleapis.com/chromium-browser-official/
CHROMIUM_BUILDDIR = $(WRKDIR)/build
CHROMIUM_TARGETS = chrome
# What the build is pointed at.  A cross build: the zedBSD tree that the
# environment file belongs to holds the host's LLVM (build/llvm), the sysroot
# and the shared libraries (build/ARCH/dynamic).  A native build: the
# running system.
CHROMIUM_TREE = $(firstword $(subst /build/, ,$(ZEDBSD_CROSS_SYSROOT)/))
CHROMIUM_LLVM = $(if $(ZPORTS_CROSS),$(CHROMIUM_TREE)/build/llvm/bin,$(LOCALBASE)/bin)
CHROMIUM_SYSROOT = $(if $(ZPORTS_CROSS),$(ZEDBSD_CROSS_SYSROOT),/)
CHROMIUM_DYNAMIC = $(if $(ZPORTS_CROSS),$(patsubst %/sysroot,%/dynamic,$(ZEDBSD_CROSS_SYSROOT)),/usr/lib)
CHROMIUM_GN = $(if $(ZPORTS_CROSS),$(WRKSRC)/buildtools/linux64/gn,gn)
CHROMIUM_NINJA = ninja
CHROMIUM_CPU_x86_64 = x64
CHROMIUM_CPU_aarch64 = arm64
CHROMIUM_CPU_riscv64 = riscv64
BUILD_DEPENDS = bin/ninja:devel/ninja bin/python3:lang/python \
	$(if $(ZPORTS_CROSS),,bin/gn:devel/gn)
BUILD_CMD = sh '$(FILESDIR)/build.sh' '$(WRKSRC)' '$(CHROMIUM_BUILDDIR)' \
	'$(FILESDIR)/args.gn.in' '$(CHROMIUM_GN)' '$(CHROMIUM_NINJA)' '$(CHROMIUM_LLVM)' \
	'$(CHROMIUM_SYSROOT)' '$(CHROMIUM_DYNAMIC)' '$(CHROMIUM_CPU_$(ARCH))' \
	'$(MAKE_JOBS)' $(CHROMIUM_TARGETS)
STAGE_CMD = sh '$(FILESDIR)/stage.sh' build '$(CHROMIUM_BUILDDIR)' '$(STAGEDIR)$(PREFIX)' \
	'$(PREFIX)' '$(FILESDIR)' '$(STRIP)' '$(READELF)'
endif

# The shared libraries of the Keiland desktop (in /usr/lib) and the C library
# (in /lib), in the base system.  A cross build does not look at the host's
# directories.
BASE_DEPENDS = $(if $(ZPORTS_CROSS),,/usr/lib/libkeiland.so /usr/lib/libvulkan.so \
	/usr/lib/libwayland-client.so /lib/libc.so)

include ../../Mk/port.mk
