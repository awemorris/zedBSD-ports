# zedBSD-ports: devel/libcxx
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The LLVM C++ runtime: libunwind, libc++abi and libc++, built together from
# the runtimes tree of the LLVM release that the compiler (lang/clang) comes
# from.  PREFIX/lib holds libunwind.so.1, libc++abi.so.1 and libc++.so.1 (the
# names the loader looks for, the soname of each) with the unversioned links
# the linker looks for, and PREFIX/include/c++/v1 and the unwinder's headers
# are the development files.  The loader searches /usr/local/lib itself.
#
# The compiler of the system is linked to this runtime, and a C++ program of
# the system is too, so the port is a bootstrap one: it is built for zedBSD
# on another system with the cross toolchain (see "Cross building" in the
# README), not on zedBSD, where it would need the compiler that needs it.
#
#	make ZEDBSD_CROSS_ENV=.../environment.sh package
#
# The source is the whole LLVM tarball (about 180 MiB, and the same file the
# zedBSD tree's own toolchain build fetches); only runtimes/, libunwind/,
# libcxxabi/, libcxx/ and the cmake files they include are read.  One patch
# (files in patches/) tells libc++ which of its locale backends zedBSD's C
# library matches.  This port does not build LLVM itself: the compiler that
# builds the runtime is the cross toolchain of the zedBSD tree.

PORTNAME = libcxx
DISTVERSION = 23.1.0
COMMENT = LLVM C++ standard library, C++ ABI library and unwinder
WWW = https://libcxx.llvm.org/
LICENSE = Apache-2.0 WITH LLVM-exception
LICENSE_FILE = libcxx/LICENSE.TXT

MASTER_SITES = https://github.com/llvm/llvm-project/releases/download/llvmorg-$(DISTVERSION)/
DISTFILES = llvm-project-$(DISTVERSION).src.tar.xz
WRKSRC = $(WRKDIR)/llvm-project-$(DISTVERSION).src

CROSS_BUILD = only
ONLY_FOR_ARCHS = x86_64

USES = cmake

# What each option is for:
#   LIBCXX_HAS_MUSL_LIBC   is off: it does not mean "not glibc", it means the
#                          libc is musl, and libc++ then reaches for musl's
#                          own internal headers, which zedBSD does not have.
#   -z defs is removed     (below) the runtime loader supplies __tls_get_addr,
#                          and the shared C library leaves it undefined for
#                          the same reason; a link that forbids an undefined
#                          symbol cannot say so.
#   *_ENABLE_SHARED/STATIC only shared objects are installed.
#   LIBCXXABI_USE_LLVM_UNWINDER ties the ABI library to libunwind, which is
#                          the only unwinder zedBSD has.
#   *_ENABLE_THREADS       zedBSD's C library has pthreads.
#   *_HAS_*_LIB            none of the separate libraries these look for
#                          (libgcc_s, libatomic) exist here.
#   _LIBCPP_PROVIDES_DEFAULT_RUNE_TABLE: the ctype facet classifies characters
#                          from a table that each system supplies in its own
#                          way (a BSD rune table, glibc's __ctype_b_loc);
#                          zedBSD has none of those, so libc++ uses the table
#                          it carries for this case.  It is a site define,
#                          written into __config_site, because the headers
#                          read it too: a program that includes <locale> has
#                          to agree with the library about it.
CMAKE_ARGS = \
	-DLIBCXX_EXTRA_SITE_DEFINES=_LIBCPP_PROVIDES_DEFAULT_RUNE_TABLE \
	-DLIBCXX_ENABLE_ABI_LINKER_SCRIPT=OFF \
	-DLIBCXX_HAS_GCC_LIB=OFF \
	-DLLVM_ENABLE_RUNTIMES='libunwind;libcxxabi;libcxx' \
	-DLLVM_TARGETS_TO_BUILD=X86 \
	-DLIBCXX_HAS_MUSL_LIBC=OFF \
	-DLIBCXX_ENABLE_SHARED=ON \
	-DLIBCXX_ENABLE_STATIC=OFF \
	-DLIBCXX_ENABLE_THREADS=ON \
	-DLIBCXX_HAS_PTHREAD_API=ON \
	-DLIBCXX_ENABLE_FILESYSTEM=ON \
	-DLIBCXX_ENABLE_LOCALIZATION=ON \
	-DLIBCXX_USE_COMPILER_RT=ON \
	-DLIBCXX_CXX_ABI=libcxxabi \
	-DLIBCXXABI_ENABLE_SHARED=ON \
	-DLIBCXXABI_ENABLE_STATIC=OFF \
	-DLIBCXXABI_ENABLE_THREADS=ON \
	-DLIBCXXABI_USE_LLVM_UNWINDER=ON \
	-DLIBCXXABI_USE_COMPILER_RT=ON \
	-DLIBUNWIND_ENABLE_SHARED=ON \
	-DLIBUNWIND_ENABLE_STATIC=OFF \
	-DLIBUNWIND_ENABLE_THREADS=ON \
	-DLIBUNWIND_USE_COMPILER_RT=ON \
	-DLIBCXX_HAS_GCC_S_LIB=OFF \
	-DLIBCXX_HAS_ATOMIC_LIB=OFF \
	-DLIBCXXABI_HAS_GCC_S_LIB=OFF \
	-DLIBUNWIND_HAS_GCC_S_LIB=OFF \
	-DLIBCXX_INCLUDE_BENCHMARKS=OFF \
	-DLIBCXX_INCLUDE_TESTS=OFF \
	-DLIBCXXABI_INCLUDE_TESTS=OFF \
	-DLIBUNWIND_INCLUDE_TESTS=OFF

# Not shipped: the experimental library and the module description (they are
# for programs that ask for them), the sources of the standard modules, and
# the headers of the unwinder for a system that is not this one.
STAGE_REMOVE = lib/libc++experimental.a lib/libc++.modules.json share \
	include/mach-o include/libunwind.modulemap

include ../../Mk/port.mk

# The CMake project is runtimes/, not the top of the tree (which has no
# CMakeLists.txt), and the patches are made against the top; so the
# configure of Mk/uses/cmake.mk is given the other source directory here.  The
# compiler comes from the toolchain file, so the build's compiler and linker
# settings (ZPORTS_ENV) are left out: they would put -rpath into libraries
# that are found by the loader's own search.
CONFIGURE_CMD = $(CMAKE_PREPARE)env $(CONFIGURE_ENV) $(CMAKE_BIN) \
	-S '$(WRKSRC)/runtimes' -B '$(CMAKE_BUILD_DIR)' -G Ninja \
	-DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX='$(PREFIX)' $(CMAKE_ARGS) \
	&& sed -i 's/-Wl,-z,defs//g' '$(CMAKE_BUILD_DIR)/build.ninja'
BUILD_CMD = env $(MAKE_ENV) $(NINJA_BIN) -C '$(CMAKE_BUILD_DIR)' -j $(MAKE_JOBS)
