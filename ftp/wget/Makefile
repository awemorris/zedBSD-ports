# zedBSD-ports: ftp/wget
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU Wget on the OpenSSL port and zlib.  The CA bundle is the base system's.
# libpsl, libidn2, PCRE, libuuid and the translations are not used.

PORTNAME = wget
DISTVERSION = 1.25.0
COMMENT = Retrieve files over HTTP, HTTPS and FTP
WWW = https://www.gnu.org/software/wget/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/wget/

CPPFLAGS = -include assert.h

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libssl.so:security/openssl lib/libz.so:archivers/zlib
CONFIGURE_ARGS = --with-ssl=openssl --with-zlib --with-ca-bundle=/etc/ssl/cert.pem \
	--without-libpsl --disable-nls --disable-pcre --disable-pcre2 --without-libuuid \
	--disable-iri --disable-ntlm \
	OPENSSL_CFLAGS='-I$(LOCALBASE)/include' OPENSSL_LIBS='-L$(LOCALBASE)/lib -lssl -lcrypto' \
	ZLIB_CFLAGS='-I$(LOCALBASE)/include' ZLIB_LIBS='-L$(LOCALBASE)/lib -lz' \
	gl_cv_func_fflush_stdin=yes

STAGE_REMOVE = share/man share/info share/doc share/locale etc

include ../../Mk/port.mk
