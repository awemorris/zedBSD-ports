# zedBSD-ports: security/gnutls
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GnuTLS (libgnutls.so and the tools gnutls-cli, gnutls-serv, certtool,
# psktool...), over nettle and libtasn1.  The included libunistring is used;
# there is no p11-kit, IDN, TPM, compression of certificates, documentation
# or NLS.  The CA certificates are the base system's /etc/ssl/cert.pem.

PORTNAME = gnutls
DISTVERSION = 3.8.14
COMMENT = GNU Transport Layer Security library
WWW = https://gnutls.org/
LICENSE = LGPL-2.1-or-later AND GPL-3.0-or-later
LICENSE_FILE = COPYING.LESSERv2 COPYING

MASTER_SITES = https://www.gnupg.org/ftp/gcrypt/gnutls/v3.8/ \
	https://gnupg.org/ftp/gcrypt/gnutls/v3.8/
DISTFILES = gnutls-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
BUILD_DEPENDS = $(LOCALBASE)/bin/pkgconf:devel/pkgconf
LIB_DEPENDS = lib/libnettle.so:security/nettle lib/libhogweed.so:security/nettle \
	lib/libgmp.so:math/gmp lib/libtasn1.so:security/libtasn1
# gnulib's test of fflush(stdin) fails here, which makes it swap in its own
# fseeko.c, and that one does not build on zedBSD ("Please port gnulib
# fseeko.c").  The system's fseeko is used.
CONFIGURE_ARGS = gl_cv_func_fflush_stdin=yes --with-included-unistring --without-p11-kit --without-idn \
	--without-tpm --without-tpm2 --with-zlib=no --with-brotli=no --with-zstd=no \
	--disable-doc --disable-manpages --disable-tests --disable-cxx \
	--disable-libdane --disable-valgrind-tests --disable-full-test-suite \
	--with-default-trust-store-file=/etc/ssl/cert.pem

STAGE_REMOVE = lib/*.la share/info share/man share/doc

include ../../Mk/port.mk
