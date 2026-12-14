# zedBSD-ports: devel/flex
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# flex, the lexical analyzer generator (PREFIX/bin/flex, libfl).  It runs the
# system's m4 at run time.

PORTNAME = flex
DISTVERSION = 2.6.4
COMMENT = Fast lexical analyzer generator
WWW = https://github.com/westes/flex
LICENSE = BSD-2-Clause
LICENSE_FILE = COPYING

MASTER_SITES = https://github.com/westes/flex/releases/download/v$(DISTVERSION)/

BUILD_DEPENDS = $(LOCALBASE)/bin/m4:devel/m4
RUN_DEPENDS = bin/m4:devel/m4
USES = configure gmake
GNU_CONFIGURE = yes
# gnulib's test of fflush(stdin) fails here, which makes it swap in its own
# fseeko.c, and that one does not build on zedBSD ("Please port gnulib
# fseeko.c").  The system's fseeko is used.  explicit_bzero is in <strings.h>
# only, where gnulib does not look for it: gnulib's own is used.
CONFIGURE_ARGS = --disable-nls --disable-shared M4='$(LOCALBASE)/bin/m4' gl_cv_func_fflush_stdin=yes \
	ac_cv_func_explicit_bzero=no

STAGE_REMOVE = share/info share/man share/doc share/locale lib/*.la

include ../../Mk/port.mk
