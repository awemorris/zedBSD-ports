# zedBSD-ports: security/openssl
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# OpenSSL (libssl, libcrypto and the openssl program) for the ports that
# build against it, in the 3.5 long-term support series.
#
# The base system has libssl-compat and libcrypto-compat in /lib (the SSL
# and crypto of fetch, ssh and the base's other programs), and this does not
# replace them: it installs libssl.so.3 and libcrypto.so.3 (the names the
# upstream gives them, so that no soname is the base's) and the headers
# under PREFIX.  A program of the base finds the base's libraries first (the
# loader searches /lib and /usr/lib before /usr/local/lib and the base's
# programs have no run-time path); a program of the ports is linked with
# -rpath PREFIX/lib and finds these.
#
# The zedbsd-* targets of Configure are in patches/ (Configurations/
# 50-zedbsd.conf, and a header that adds what zedBSD keeps in other
# places than OpenSSL looks for).  no-asm: the perlasm code is not tried on
# zedBSD yet.  no-engine, no-dso and no-module: nothing loads code at run time
# here (a legacy provider, for one, is not built).  The deprecated
# interfaces are kept: OpenSSH is written against EC_KEY, which is among
# them.
#
# Configure and its generators are Perl.  In a cross build it is the host's
# perl (only the build runs it); a native build needs lang/perl5.  The
# configuration files are in PREFIX/etc/ssl, and cert.pem there is a link to
# the base system's /etc/ssl/cert.pem, the one list of trusted
# certificates.

PORTNAME = openssl
DISTVERSION = 3.5.10
COMMENT = TLS and general-purpose cryptography library
WWW = https://www.openssl-library.org/
LICENSE = Apache-2.0
LICENSE_FILE = LICENSE.txt

MASTER_SITES = https://github.com/openssl/openssl/releases/download/openssl-$(DISTVERSION)/ \
	https://www.openssl.org/source/

ifeq ($(ARCH),x86_64)
OPENSSL_TARGET = zedbsd-x86_64
else ifeq ($(ARCH),aarch64)
OPENSSL_TARGET = zedbsd-aarch64
else ifeq ($(ARCH),riscv64)
OPENSSL_TARGET = zedbsd-riscv64
else
OPENSSL_TARGET = zedbsd-x86
endif

USES = gmake
BUILD_DEPENDS = bin/perl:lang/perl5

CONFIGURE_SCRIPT = Configure
OPENSSL_PERL = $(if $(ZPORTS_CROSS),perl,$(LOCALBASE)/bin/perl)
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	$(OPENSSL_PERL) ./Configure $(OPENSSL_TARGET) \
	--prefix='$(PREFIX)' --openssldir='$(PREFIX)/etc/ssl' --libdir=lib \
	shared threads no-asm no-tests no-docs no-engine no-dso no-module \
	CC='$(CC)' $(if $(ZPORTS_CROSS),AR='$(AR)' RANLIB='$(RANLIB)')
INSTALL_TARGET = install_sw install_ssldirs

# The list of trusted certificates is the base system's.
POST_STAGE_CMD = ln -s /etc/ssl/cert.pem '$(STAGEDIR)$(PREFIX)/etc/ssl/cert.pem'

# The libraries are the shared ones only.
STAGE_REMOVE = lib/*.a

include ../../Mk/port.mk
