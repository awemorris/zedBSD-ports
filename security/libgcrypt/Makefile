# zedBSD-ports: security/libgcrypt
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Libgcrypt, the cryptographic library of GnuPG (ciphers, hashes, public key
# algorithms, random numbers).  Built without the assembler implementations
# (--disable-asm): the C versions are used, and the build does not depend on
# the assembler dialect of the base system's toolchain.

PORTNAME = libgcrypt
DISTVERSION = 1.12.5
COMMENT = General purpose cryptographic library of GnuPG
WWW = https://gnupg.org/software/libgcrypt/
LICENSE = LGPL-2.1-or-later AND GPL-2.0-or-later
LICENSE_FILE = COPYING.LIB

MASTER_SITES = https://gnupg.org/ftp/gcrypt/libgcrypt/ https://www.gnupg.org/ftp/gcrypt/libgcrypt/
DISTFILES = libgcrypt-$(DISTVERSION).tar.bz2

# explicit_bzero is declared in <strings.h> of the base system (not <string.h>).
CPPFLAGS = -include strings.h

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libgpg-error.so:security/libgpg-error
CONFIGURE_ARGS = --with-libgpg-error-prefix='$(LOCALBASE)' --disable-asm \
	--disable-doc

STAGE_REMOVE = lib/*.la share/info share/man share/doc

include ../../Mk/port.mk
