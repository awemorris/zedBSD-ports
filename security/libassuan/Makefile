# zedBSD-ports: security/libassuan
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libassuan, the IPC library GnuPG's programs talk to each other with (the
# Assuan protocol over Unix sockets).

PORTNAME = libassuan
DISTVERSION = 3.0.2
COMMENT = IPC library of GnuPG (the Assuan protocol)
WWW = https://gnupg.org/software/libassuan/
LICENSE = LGPL-2.1-or-later AND GPL-3.0-or-later
LICENSE_FILE = COPYING.LIB

MASTER_SITES = https://gnupg.org/ftp/gcrypt/libassuan/ https://www.gnupg.org/ftp/gcrypt/libassuan/
DISTFILES = libassuan-$(DISTVERSION).tar.bz2

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libgpg-error.so:security/libgpg-error
CONFIGURE_ARGS = --with-libgpg-error-prefix='$(LOCALBASE)'

STAGE_REMOVE = lib/*.la share/info share/man share/doc

include ../../Mk/port.mk
