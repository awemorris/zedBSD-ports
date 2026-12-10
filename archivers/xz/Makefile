# zedBSD-ports: archivers/xz
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# XZ Utils: xz, unxz, xzcat, lzma and liblzma.  A bootstrap port
# (plan/ws418): the base system reads gzip but not xz, and the ports whose
# upstream gives only a .tar.xz take this one first (Mk/port.mk adds it
# to their EXTRACT_DEPENDS).

PORTNAME = xz
DISTVERSION = 5.8.5
COMMENT = LZMA/XZ data compression utilities and library
WWW = https://tukaani.org/xz/
# liblzma and the xz program are 0BSD; the xzgrep, xzdiff, xzless and
# xzmore scripts are GPL-2.0-or-later.
LICENSE = 0BSD AND GPL-2.0-or-later
LICENSE_FILE = COPYING COPYING.0BSD COPYING.GPLv2

# The .tar.gz: the base system reads gzip, not xz.
MASTER_SITES = https://github.com/tukaani-project/xz/releases/download/v$(DISTVERSION)/ \
	https://tukaani.org/xz/

USES = configure gmake
GNU_CONFIGURE = yes
# The documentation is the man pages; the HTML and text copies are left
# out.
CONFIGURE_ARGS = --disable-doc

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
