# zedBSD-ports: security/openssl
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# OpenSSL (libssl, libcrypto and the openssl program) for the ports that
# build against it.  The base system's own TLS is libssl-compat and
# libcrypto-compat (/lib), which this does not replace.
#
# The zedbsd-* Configure targets come from the zedBSD tree's
# userland/other/openssl (patches/0001-add-zedbsd-target.patch).

PORTNAME = openssl
DISTVERSION = 3.5.8
COMMENT = TLS and general-purpose cryptography library
WWW = https://www.openssl-library.org/
LICENSE = Apache-2.0
LICENSE_FILE = LICENSE.txt

MASTER_SITES = https://github.com/openssl/openssl/releases/download/openssl-$(DISTVERSION)/

# Configure and its generators are Perl.
BUILD_DEPENDS = bin/perl:lang/perl5

ifeq ($(ARCH),x86_64)
OPENSSL_TARGET = zedbsd-x86_64
else ifeq ($(ARCH),aarch64)
OPENSSL_TARGET = zedbsd-aarch64
else ifeq ($(ARCH),riscv64)
OPENSSL_TARGET = zedbsd-riscv64
else
OPENSSL_TARGET = zedbsd-x86
endif

USES = configure gmake
CONFIGURE_SCRIPT = Configure
# no-asm: the perlasm code is not tried on zedBSD yet (as in the tree's
# package).  The configuration files go to PREFIX/openssl.
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	$(LOCALBASE)/bin/perl ./Configure $(OPENSSL_TARGET) \
	--prefix='$(PREFIX)' --openssldir='$(PREFIX)/openssl' --libdir=lib \
	shared threads no-asm no-tests no-docs CC='$(CC)'
INSTALL_TARGET = install_sw install_ssldirs

include ../../Mk/port.mk
