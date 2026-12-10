# zedBSD-ports: devel/pkgconf
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# pkgconf, with pkg-config as another name for it.  It looks in the ports'
# directories first, then in the base system's /usr/lib/pkgconfig.
#
# (The zedBSD tree also builds pkgconf for its own cross builds,
# userland/packages/pkgconf; that one is for the host and is separate.)

PORTNAME = pkgconf
DISTVERSION = 3.0.11
COMMENT = Utility to help configure compiler and linker flags
WWW = https://gitea.treehouse.systems/ariadne/pkgconf
LICENSE = ISC
LICENSE_FILE = COPYING

MASTER_SITES = https://distfiles.ariadne.space/pkgconf/

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = \
	--with-pkg-config-dir=$(LOCALBASE)/lib/pkgconfig:$(LOCALBASE)/share/pkgconfig:/usr/lib/pkgconfig:/usr/share/pkgconfig \
	--with-system-libdir=/usr/lib \
	--with-system-includedir=/usr/include

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la

# The upstream installs no pkg-config: it is the name most builds call.
POST_STAGE_CMD = ln -s pkgconf '$(STAGEDIR)$(PREFIX)/bin/pkg-config'

include ../../Mk/port.mk
