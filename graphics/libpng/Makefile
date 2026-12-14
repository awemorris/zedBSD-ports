# zedBSD-ports: graphics/libpng
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libpng, the PNG reference library (PREFIX/lib/libpng16.so).  FreeType reads
# the PNG glyphs of colour emoji fonts through it, and GTK decodes PNG images
# with it.
#
# Mk/scripts/autotools.sh teaches the tree's libtool the name zedBSD, so
# the upstream configure is used.

PORTNAME = libpng
DISTVERSION = 1.6.58
COMMENT = PNG reference library
WWW = http://www.libpng.org/pub/png/libpng.html
LICENSE = Libpng-2.0
LICENSE_FILE = LICENSE

# The .tar.gz: the base system reads gzip, not xz.
MASTER_SITES = https://download.sourceforge.net/libpng/

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libz.so:archivers/zlib

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la bin/libpng*-config share/man

include ../../Mk/port.mk
