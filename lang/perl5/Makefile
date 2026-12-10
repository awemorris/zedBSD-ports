# zedBSD-ports: lang/perl5
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Perl 5.  A bootstrap port (plan/ws418): OpenSSL's Configure, autoconf's
# generated helpers and many test suites are Perl, and the base system has
# none.  Configure is a sh script; patches/ adds its hints for zedBSD.

PORTNAME = perl5
DISTVERSION = 5.42.3
DISTFILES = perl-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/perl-$(DISTVERSION)
COMMENT = Practical Extraction and Report Language
WWW = https://www.perl.org/
LICENSE = Artistic-1.0-Perl OR GPL-1.0-or-later
LICENSE_FILE = Artistic Copying

MASTER_SITES = https://www.cpan.org/src/5.0/

# Configure asks nothing (-des) and is told the system (its own guess for
# an unknown uname is sysv, which reads no hints); the interpreter links
# libperl in (no libperl.so to find at run time); the man pages go under
# share/man; no /usr/bin/perl link.
CONFIGURE_SCRIPT = Configure
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	sh ./Configure -des -Dosname=zedbsd -Dprefix='$(PREFIX)' -Dcc='$(CC)' \
	-Doptimize='$(CFLAGS)' -Dldflags='$(ZPORTS_LDFLAGS)' \
	-Dman1dir='$(PREFIX)/share/man/man1' -Dman3dir='$(PREFIX)/share/man/man3' \
	-Dinstallusrbinperl=undef -Dmake='$(MAKE_CMD)' -Uusethreads

include ../../Mk/port.mk
