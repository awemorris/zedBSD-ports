# zedBSD-ports: security/libksba
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# KSBA, the X.509 certificate and CMS library GnuPG's gpgsm and dirmngr use.

PORTNAME = libksba
DISTVERSION = 1.9.2
COMMENT = X.509 and CMS library of GnuPG
WWW = https://gnupg.org/software/libksba/
LICENSE = LGPL-3.0-or-later OR GPL-2.0-or-later
LICENSE_FILE = COPYING.LGPLv3

MASTER_SITES = https://gnupg.org/ftp/gcrypt/libksba/ https://www.gnupg.org/ftp/gcrypt/libksba/
DISTFILES = libksba-$(DISTVERSION).tar.bz2

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libgpg-error.so:security/libgpg-error
CONFIGURE_ARGS = --with-libgpg-error-prefix='$(LOCALBASE)'

STAGE_REMOVE = lib/*.la share/info share/man share/doc

include ../../Mk/port.mk
