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

USES = cmake cxx
CMAKE_ARGS = -DBUILD_TESTING=OFF

include ../../Mk/port.mk
