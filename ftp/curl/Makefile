# zedBSD-ports: ftp/curl
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# curl, the command line tool for transferring data with URLs, and libcurl
# (PREFIX/lib/libcurl.so.4), built against the OpenSSL port and zlib.  The
# CA bundle is the base system's, /etc/ssl/cert.pem.
#
# libpsl, libidn2, libssh2, nghttp2, brotli, zstd, LDAP and GSSAPI are not
# used.  The manual pages are not made (they need Perl).

PORTNAME = curl
DISTVERSION = 8.22.0
COMMENT = Command line tool and library for transferring data with URLs
WWW = https://curl.se/
LICENSE = curl
LICENSE_FILE = COPYING

MASTER_SITES = https://curl.se/download/

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libssl.so:security/openssl lib/libz.so:archivers/zlib
CONFIGURE_ARGS = --with-openssl='$(LOCALBASE)' --with-zlib='$(LOCALBASE)' \
	--with-ca-bundle=/etc/ssl/cert.pem --without-ca-path \
	--without-libpsl --without-libidn2 --without-libssh2 --without-nghttp2 \
	--without-brotli --without-zstd --disable-ldap --disable-ldaps \
	--disable-docs --disable-manual --disable-versioned-symbols

STAGE_REMOVE = lib/*.la share/man bin/curl-config share/aclocal

include ../../Mk/port.mk
