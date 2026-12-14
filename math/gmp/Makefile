# zedBSD-ports: math/gmp
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GMP, the GNU multiple precision arithmetic library (libgmp.so).  The
# generic x86_64 assembler code is used (config.guess answers
# x86_64-unknown-zedbsd, not a CPU model).  The C++ class library is not made.

PORTNAME = gmp
DISTVERSION = 6.3.0
COMMENT = GNU multiple precision arithmetic library
WWW = https://gmplib.org/
LICENSE = LGPL-3.0-or-later OR GPL-2.0-or-later
LICENSE_FILE = COPYING.LESSERv3 COPYINGv2 COPYINGv3

MASTER_SITES = https://gmplib.org/download/gmp/ https://ftp.gnu.org/gnu/gmp/
DISTFILES = gmp-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
BUILD_DEPENDS = $(LOCALBASE)/bin/m4:devel/m4
CONFIGURE_ARGS = --disable-cxx M4='$(LOCALBASE)/bin/m4'

STAGE_REMOVE = lib/*.la share/info

include ../../Mk/port.mk
