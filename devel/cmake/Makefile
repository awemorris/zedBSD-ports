# zedBSD-ports: devel/cmake
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# CMake: cmake, ctest and cpack (PREFIX/bin) with the modules, templates and
# help they read (PREFIX/share/cmake-MAJOR.MINOR).  It is C++, so it links the
# LLVM C++ library (devel/libcxx).
#
# Built with CMake itself, so the build needs a cmake and a ninja that run;
# the port is made for zedBSD on another system, with the host's tools (see
# "Cross building" in the README), and not on zedBSD.
#
# The libraries: zlib, bzip2 and liblzma are the ports' (LIB_DEPENDS).  The
# others (libarchive, curl, expat, libuv, jsoncpp, librhash, zstd, nghttp2)
# are the copies in CMake's own source, which is what its upstream build is
# tested with, and make this port independent of the ports of those
# libraries.  The bundled curl is built without OpenSSL, so cmake's
# file(DOWNLOAD) and ExternalProject reach http: and ftp: only, not https:.
#
# Patch 0001 teaches CMake the system name zedBSD (the cross toolchain file
# sets CMAKE_SYSTEM_NAME to it).

PORTNAME = cmake
DISTVERSION = 4.5.1
COMMENT = Cross-platform build system generator
WWW = https://cmake.org/
LICENSE = BSD-3-Clause
LICENSE_FILE = LICENSE.rst

MASTER_SITES = https://github.com/Kitware/CMake/releases/download/v$(DISTVERSION)/ \
	https://cmake.org/files/v4.5/

CROSS_BUILD = only

USES = cmake
LIB_DEPENDS = lib/libz.so.1:archivers/zlib lib/libbz2.so.1.0:archivers/bzip2 \
	lib/liblzma.so.5:archivers/xz lib/libc++.so.1:devel/libcxx

# What the driver of the cross toolchain does not do by itself: find the
# C++ headers and the runtime of devel/libcxx, which are in the directory of
# the libraries the build is given, and link them (in LDFLAGS, which CMake
# takes into every link, its own tests of the compiler too; the linker does
# not care about the order of shared libraries).  (On zedBSD the
# configuration file of clang++ does this.)
CXXDEPS = $(CROSS_DEPENDS_ROOT)$(LOCALBASE)
LDFLAGS = -lc++ -lc++abi -lunwind
CMAKE_ARGS = -DBUILD_TESTING=OFF -DBUILD_CursesDialog=OFF -DBUILD_QtDialog=OFF \
	-DCMAKE_USE_OPENSSL=OFF \
	-DCMAKE_USE_SYSTEM_LIBRARY_ZLIB=ON \
	-DCMAKE_USE_SYSTEM_LIBRARY_BZIP2=ON \
	-DCMAKE_USE_SYSTEM_LIBRARY_LIBLZMA=ON \
	-DCMAKE_DOC_DIR=share/doc/cmake \
	-DCMAKE_CXX_FLAGS='-isystem $(CXXDEPS)/include/c++/v1'

include ../../Mk/port.mk

# The program is stripped (CMake's install/strip target, with the toolchain's
# strip), as it is installed.
STAGE_CMD = env DESTDIR='$(STAGEDIR)' $(NINJA_BIN) -C '$(CMAKE_BUILD_DIR)' install/strip
