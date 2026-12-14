# zedBSD-ports: devel/npth
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# nPth, the new portable threads library that GnuPG's agent and dirmngr use
# (it wraps pthreads with the blocking calls made cooperative).

PORTNAME = npth
DISTVERSION = 1.8
COMMENT = New portable threads library
WWW = https://gnupg.org/software/npth/
LICENSE = LGPL-2.1-or-later OR GPL-2.0-or-later
LICENSE_FILE = COPYING.LIB

MASTER_SITES = https://gnupg.org/ftp/gcrypt/npth/ https://www.gnupg.org/ftp/gcrypt/npth/
DISTFILES = npth-$(DISTVERSION).tar.bz2

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-tests

STAGE_REMOVE = lib/*.la share/man share/doc

include ../../Mk/port.mk
