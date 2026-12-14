# zedBSD-ports: devel/bison
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU Bison, the parser generator (PREFIX/bin/bison, yacc).  A build tool of
# PostgreSQL and many others; it runs the system's m4 at run time.

PORTNAME = bison
DISTVERSION = 3.8.2
COMMENT = GNU parser generator
WWW = https://www.gnu.org/software/bison/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/bison/
DISTFILES = bison-$(DISTVERSION).tar.xz

BUILD_DEPENDS = $(LOCALBASE)/bin/m4:devel/m4
RUN_DEPENDS = bin/m4:devel/m4
USES = configure gmake
GNU_CONFIGURE = yes
# gnulib's test of fflush(stdin) fails here, which makes it swap in its own
# fseeko.c, and that one does not build on zedBSD ("Please port gnulib
# fseeko.c").  The system's fseeko is used.  explicit_bzero is in <strings.h>
# only, and so are ffs and ffsl, where gnulib does not look for them: its own
# are used.
CONFIGURE_ARGS = --disable-nls M4='$(LOCALBASE)/bin/m4' gl_cv_func_fflush_stdin=yes \
	ac_cv_func_explicit_bzero=no ac_cv_func_ffsl=no MAKE=gmake

STAGE_REMOVE = share/info share/man share/doc share/locale lib/charset.alias

include ../../Mk/port.mk
