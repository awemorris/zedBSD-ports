# zedBSD-ports: security/libgpg-error
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libgpg-error (libgpg-error.so, gpg-error, gpgrt-config): the error codes and
# the small runtime (gpgrt) the GnuPG libraries share.  The error messages are
# in English only (no NLS), and the documentation, the static library and the
# tests are not made.

PORTNAME = libgpg-error
DISTVERSION = 1.62
COMMENT = Error codes and the common runtime of the GnuPG libraries
WWW = https://gnupg.org/software/libgpg-error/
LICENSE = LGPL-2.1-or-later AND GPL-2.0-or-later
LICENSE_FILE = COPYING.LIB

MASTER_SITES = https://gnupg.org/ftp/gcrypt/libgpg-error/ \
	https://www.gnupg.org/ftp/gcrypt/libgpg-error/
DISTFILES = libgpg-error-$(DISTVERSION).tar.bz2

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-tests --disable-doc --disable-languages

STAGE_REMOVE = lib/*.la share/info share/man share/doc share/locale

include ../../Mk/port.mk
