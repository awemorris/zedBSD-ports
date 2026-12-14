# zedBSD-ports: graphics/libjpeg-turbo
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libjpeg-turbo, the JPEG codec (PREFIX/lib/libjpeg.so.62: the libjpeg 6b
# interface, which is what GTK and gdk-pixbuf decode JPEG images with).
#
# The shared library only, without the TurboJPEG API and the tools.  The
# x86-64 SIMD code needs the NASM assembler, which zedBSD has not, so it is
# left out there (clang's assembler does not read NASM's syntax); the other
# machines' SIMD code is C intrinsics and stays.

PORTNAME = libjpeg-turbo
DISTVERSION = 3.2.0
COMMENT = JPEG image codec
WWW = https://libjpeg-turbo.org/
LICENSE = IJG AND BSD-3-Clause AND Zlib
LICENSE_FILE = LICENSE.md

MASTER_SITES = https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/$(DISTVERSION)/

USES = cmake
# HAVE_VERSION_SCRIPT is set false ahead of upstream's probe: the loader does
# not read symbol versions.
CMAKE_ARGS = -DCMAKE_INSTALL_LIBDIR=lib -DENABLE_SHARED=ON -DENABLE_STATIC=OFF \
	-DWITH_TURBOJPEG=OFF -DWITH_TOOLS=OFF -DWITH_TESTS=OFF \
	-DHAVE_VERSION_SCRIPT=FALSE \
	$(if $(filter x86_64,$(ARCH)),-DWITH_SIMD=OFF)

STAGE_REMOVE = share/man share/doc

include ../../Mk/port.mk
