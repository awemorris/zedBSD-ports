# zedBSD-ports: devel/m4
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU m4, the macro processor (PREFIX/bin/m4).  The system's own m4 takes
# only -s, -D and -U; Bison, flex and autoconf need the GNU options.

PORTNAME = m4
DISTVERSION = 1.4.19
COMMENT = GNU macro processor
WWW = https://www.gnu.org/software/m4/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/m4/
DISTFILES = m4-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
# gnulib's test of fflush(stdin) fails here, which makes it swap in its own
# fseeko.c, and that one does not build on zedBSD ("Please port gnulib
# fseeko.c").  The system's fseeko is used.  explicit_bzero is in <strings.h>
# only, where gnulib does not look for it: gnulib's own is used.
CONFIGURE_ARGS = --disable-nls --disable-assert gl_cv_func_fflush_stdin=yes \
	ac_cv_func_explicit_bzero=no

STAGE_REMOVE = share/info share/man share/doc share/locale lib/charset.alias

include ../../Mk/port.mk
