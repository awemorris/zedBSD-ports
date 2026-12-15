# zedBSD-ports: devel/p5-Parse-Yapp
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Parse::Yapp, the yacc-like LALR parser generator for Perl (the modules in
# perl's site library and the yapp program).  Samba's IDL compiler (pidl)
# needs Parse::Yapp::Driver.  The manual pages are not installed.

PORTNAME = p5-Parse-Yapp
DISTVERSION = 1.21
COMMENT = Perl extension for generating and using LALR parsers
WWW = https://metacpan.org/dist/Parse-Yapp
LICENSE = Artistic-1.0-Perl OR GPL-1.0-or-later
LICENSE_FILE = README

MASTER_SITES = https://cpan.metacpan.org/authors/id/W/WB/WBRASWELL/
DISTFILES = Parse-Yapp-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/Parse-Yapp-$(DISTVERSION)

BUILD_DEPENDS = $(LOCALBASE)/bin/perl:lang/perl5
RUN_DEPENDS = $(LOCALBASE)/bin/perl:lang/perl5

# perl's own make files (ExtUtils::MakeMaker) are written for the make perl
# was built with; gmake runs them.
USES = gmake
CONFIGURE_SCRIPT = Makefile.PL
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	'$(LOCALBASE)/bin/perl' Makefile.PL INSTALLDIRS=site INSTALLSITEMAN1DIR=none \
	INSTALLSITEMAN3DIR=none

STAGE_REMOVE = lib/perl5/*/*/perllocal.pod lib/perl5/*/perllocal.pod

include ../../Mk/port.mk
