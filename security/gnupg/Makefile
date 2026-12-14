# zedBSD-ports: security/gnupg
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GnuPG 2.4 (the long term support series): gpg, gpg-agent, gpgsm, gpgconf,
# gpg-connect-agent and the tools.  dirmngr is not built (it needs GnuTLS or
# NTBTLS).  OpenPGP and S/MIME with the
# local libraries only: no LDAP, no SQLite (the trust database is the native
# one), no TPM, no smartcard daemon (scdaemon), no GnuTLS and no NLS.  The
# documentation (info, man) is not installed.  The C library's iconv does
# UTF-8 and ASCII only, which is what the configure test of a "working iconv"
# does not know (it converts ISO-8859-1), so the answer is given.

PORTNAME = gnupg
DISTVERSION = 2.4.9
COMMENT = GNU Privacy Guard, the OpenPGP and S/MIME tools
WWW = https://gnupg.org/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://gnupg.org/ftp/gcrypt/gnupg/ https://www.gnupg.org/ftp/gcrypt/gnupg/
DISTFILES = gnupg-$(DISTVERSION).tar.bz2

# explicit_bzero is declared in <strings.h> of the base system (not <string.h>).
CPPFLAGS = -include strings.h

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libgpg-error.so:security/libgpg-error \
	lib/libassuan.so:security/libassuan \
	lib/libgcrypt.so:security/libgcrypt \
	lib/libksba.so:security/libksba \
	lib/libnpth.so:devel/npth \
	lib/libz.so:archivers/zlib
CONFIGURE_ARGS = --with-libgpg-error-prefix='$(LOCALBASE)' \
	--with-libgcrypt-prefix='$(LOCALBASE)' --with-libassuan-prefix='$(LOCALBASE)' \
	--with-ksba-prefix='$(LOCALBASE)' --with-npth-prefix='$(LOCALBASE)' \
	--with-zlib='$(LOCALBASE)' --without-readline --disable-sqlite \
	--disable-ldap --disable-gnutls --disable-scdaemon --disable-tpm2d \
	--disable-ntbtls --disable-bzip2 --disable-doc --disable-tests \
	--disable-photo-viewers --disable-card-support \
	am_cv_func_iconv_works=yes

STAGE_REMOVE = share/man share/info share/doc share/locale

include ../../Mk/port.mk
