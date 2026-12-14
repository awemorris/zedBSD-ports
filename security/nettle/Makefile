# zedBSD-ports: security/nettle
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Nettle, a low-level cryptographic library (libnettle.so, and libhogweed.so
# with the public key algorithms over GMP), and its small tools
# (nettle-hash, sexp-conv, pkcs1-conv, nettle-pbkdf2).  The documentation is
# not made.

PORTNAME = nettle
DISTVERSION = 3.10.2
COMMENT = Low-level cryptographic library
WWW = https://www.lysator.liu.se/~nisse/nettle/
LICENSE = LGPL-3.0-or-later OR GPL-2.0-or-later
LICENSE_FILE = COPYING.LESSERv3 COPYINGv2 COPYINGv3

MASTER_SITES = https://ftp.gnu.org/gnu/nettle/ https://ftpmirror.gnu.org/gnu/nettle/

USES = configure gmake
GNU_CONFIGURE = yes
BUILD_DEPENDS = $(LOCALBASE)/bin/m4:devel/m4
LIB_DEPENDS = lib/libgmp.so:math/gmp
CONFIGURE_ARGS = --disable-documentation --libdir='$(PREFIX)/lib' \
	M4='$(LOCALBASE)/bin/m4'

STAGE_REMOVE = share/info

include ../../Mk/port.mk
