# zedBSD-ports: textproc/jq
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# jq, the command line JSON processor (PREFIX/bin/jq and libjq).  The
# regular-expression library (Oniguruma) is the copy in the tarball; the
# generated parser and lexer are in the release tarball, so neither bison nor
# flex is needed.  The manual is not made.

PORTNAME = jq
DISTVERSION = 1.8.2
COMMENT = Command line JSON processor
WWW = https://jqlang.org/
LICENSE = MIT
LICENSE_FILE = COPYING

MASTER_SITES = https://github.com/jqlang/jq/releases/download/jq-$(DISTVERSION)/

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --with-oniguruma=builtin --disable-docs --disable-valgrind \
	--disable-maintainer-mode

STAGE_REMOVE = lib/*.la share/man share/doc

include ../../Mk/port.mk
