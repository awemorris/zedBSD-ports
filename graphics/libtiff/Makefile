# zedBSD-ports: graphics/libtiff
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libtiff, the TIFF image library (PREFIX/lib/libtiff.so.6) and the command
# line tools.  GTK 4 requires it.
#
# Deflate (zlib) and JPEG compression only: the other codecs' libraries are
# not ports yet.  The C++ stream library, the contrib programs and the
# documentation are not built.

PORTNAME = libtiff
DISTVERSION = 4.7.2
COMMENT = TIFF image library and tools
WWW = https://libtiff.gitlab.io/libtiff/
LICENSE = libtiff
LICENSE_FILE = LICENSE.md

MASTER_SITES = https://download.osgeo.org/libtiff/
DISTFILES = tiff-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/tiff-$(DISTVERSION)

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libz.so:archivers/zlib lib/libjpeg.so:graphics/libjpeg-turbo
CONFIGURE_ARGS = --disable-cxx --disable-docs --disable-tests --disable-contrib \
	--disable-lzma --disable-zstd --disable-webp --disable-jbig \
	--disable-lerc --disable-libdeflate --disable-ld-version-script \
	--without-x

STAGE_REMOVE = lib/*.la share/man share/doc

include ../../Mk/port.mk
