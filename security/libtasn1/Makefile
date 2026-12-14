# zedBSD-ports: security/libtasn1
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libtasn1, the ASN.1 DER library of GnuTLS (libtasn1.so, asn1Parser,
# asn1Coding, asn1Decoding).  The documentation is not made.

PORTNAME = libtasn1
DISTVERSION = 4.21.0
COMMENT = ASN.1 structure parser library
WWW = https://www.gnu.org/software/libtasn1/
LICENSE = LGPL-2.1-or-later AND GPL-3.0-or-later
LICENSE_FILE = COPYING.LESSERv2 COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/libtasn1/ https://ftpmirror.gnu.org/gnu/libtasn1/

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-doc --disable-valgrind-tests

STAGE_REMOVE = lib/*.la share/info share/man

include ../../Mk/port.mk
