# zedBSD-ports: lang/clang
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The clang C and C++ compiler for zedBSD, with the linker it drives (lld) and
# the few tools that read and change an object file: PREFIX/bin/clang (and
# clang++, cc and c++ as links to it), ld.lld (and ld), llvm-ar, llvm-ranlib,
# llvm-nm, llvm-objcopy, llvm-strip, llvm-objdump, llvm-readobj, llvm-readelf,
# lldb and lldb-server, with the shared libraries they are linked to
# (libLLVM, libclang-cpp, liblldb) and the headers the compiler supplies for
# itself in PREFIX/lib/clang/23/include.  The tools run on zedBSD; the
# compiler builds for zedBSD (x86_64-unknown-zedbsd) and nothing else.
#
# CACHE ONLY.  LLVM is built for zedBSD by the zedBSD tree's own toolchain
# build (userland/packages/clang), which needs the tree's host LLVM, cmake,
# ninja and several hours; this port does not repeat that.  Its only
# distfile is the tree that build leaves in the release bucket,
#
#	cache/zedbsd-clang-VERSION-LLVMPATCH-CLANGPATCH-ARCH[-rN].tar.gz
#
# which holds stage/usr (the install of the build, made for /usr) and
# src/llvm/LICENSE.TXT.  The stage picks the files above from it and puts
# them under PREFIX.  If the cache is not in the bucket (or does not match
# distinfo) `make fetch` stops with "no site gave ..."; there is no source
# build here.  The port is built for zedBSD on another system:
#
#	make ZEDBSD_CROSS_ENV=.../environment.sh package
#
# (a native make stops with "lang/clang: cross build only").  Nothing in the
# build runs a program of the target and the cross toolchain is not used: the
# environment file only says which machine the package is for.
#
# What the compiler needs besides itself to build a program that runs here
# is in the base system, not in this package: the C library's headers
# (/usr/include), the start file crt1.o, the compiler runtime
# libclang_rt.builtins.a and the shared C library libc.so (/usr/lib).  They
# are the development files of the base system (ROOTFS_DEVELOPMENT), which
# the system installs in /usr/include and /usr/lib, where the driver looks
# for them when it has no sysroot.  A base without them cannot link a program
# (BASE_DEPENDS names what is checked, in a native make).
#
# The C++ runtime is a package of its own (devel/libcxx): the tools here are
# linked to libc++.so.1, and clang++ finds the headers and libraries of it in
# PREFIX through clang++.cfg (files/clang++.cfg), which the driver reads when
# it runs as clang++.  cc, c++ and ld are links in PREFIX/bin because build
# systems (make's own defaults, autoconf, libtool) look for them by those
# names; the base system has none of them.

PORTNAME = clang
DISTVERSION = 23.1.0
PORTREVISION = 0
COMMENT = Clang C and C++ compiler and the LLD linker for zedBSD
WWW = https://clang.llvm.org/
LICENSE = Apache-2.0 WITH LLVM-exception
LICENSE_FILE = llvm/LICENSE.TXT

CROSS_BUILD = only
ONLY_FOR_ARCHS = x86_64

# The release of LLVM and the zedBSD patch levels the cache was built from (the
# toolchain's, mk/toolchain-llvm/version.mk, and this compiler's), and the
# revision of the cache's upload: a later upload of the same tree is -r2 and
# so on.  The one now in the bucket has no revision; it is replaced when the
# tree is built again, so distinfo would stop matching it.
CLANG_LLVM_PATCH_LEVEL = zedbsd14
CLANG_PATCH_LEVEL = zedbsd1
CLANG_CACHE_REV =
CLANG_CACHE_DISTFILE = zedbsd-clang-$(DISTVERSION)-$(CLANG_LLVM_PATCH_LEVEL)-$(CLANG_PATCH_LEVEL)-$(ARCH)$(if $(CLANG_CACHE_REV),-r$(CLANG_CACHE_REV)).tar.gz
DISTFILES = $(CLANG_CACHE_DISTFILE)
MASTER_SITES = https://pub-963f6fc4b65f454bbbe43eb2389d3a1b.r2.dev/cache/
# The cache has its own top directory names: stage/ and src/.  The extraction
# makes WRKDIR/stage; the package's stage is another directory.
WRKSRC = $(WRKDIR)/src
STAGEDIR = $(WRKDIR)/destdir
PATCHES =
BUILD_CMD = @:
STAGE_CMD = sh '$(FILESDIR)/stage.sh' '$(WRKDIR)/stage/usr' '$(STAGEDIR)$(PREFIX)' \
	'$(PREFIX)' '$(FILESDIR)'

# The C++ runtime the tools and the programs clang++ builds use.
RUN_DEPENDS = lib/libc++.so.1:devel/libcxx

# The development files of the base system (see above).  A cross build does
# not look at the host's directories.
BASE_DEPENDS = $(if $(ZPORTS_CROSS),,/usr/include/stdio.h /usr/lib/crt1.o \
	/usr/lib/libclang_rt.builtins.a /usr/lib/libc.so)

include ../../Mk/port.mk
