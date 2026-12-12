# zedBSD-ports: devel/ninja
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Ninja, the build system that CMake and Meson write their input for
# (PREFIX/bin/ninja).  It is C++, so it links the LLVM C++ library
# (devel/libcxx).
#
# Built with CMake, which is also what the cross build needs: Ninja's own
# configure.py takes the platform from the Python that runs it (the host's),
# and has no way to name another one.  The build of CMake and Ninja
# themselves needs a cmake and a ninja to exist first, so the port is made for
# zedBSD on another system, with the host's tools (see "Cross building" in the
# README), and not on zedBSD.
#
# The source is the archive GitHub makes of the release tag; the query only
# gives the file the name that the other ports' files have.

PORTNAME = ninja
DISTVERSION = 1.13.2
COMMENT = Small build system with a focus on speed
WWW = https://ninja-build.org/
LICENSE = Apache-2.0
LICENSE_FILE = COPYING

MASTER_SITES = https://github.com/ninja-build/ninja/archive/refs/tags/v$(DISTVERSION).tar.gz?distfile=

CROSS_BUILD = only

USES = cmake
LIB_DEPENDS = lib/libc++.so.1:devel/libcxx

# What the driver of the cross toolchain does not do by itself: find the
# C++ headers and the runtime of devel/libcxx, which are in the directory of
# the libraries the build is given, and link them.  (On zedBSD the
# configuration file of clang++ does this.)
CXXDEPS = $(CROSS_DEPENDS_ROOT)$(LOCALBASE)
CMAKE_ARGS = -DBUILD_TESTING=OFF \
	-DCMAKE_CXX_FLAGS='-isystem $(CXXDEPS)/include/c++/v1' \
	-DCMAKE_CXX_STANDARD_LIBRARIES='-lc++ -lc++abi -lunwind'

include ../../Mk/port.mk
