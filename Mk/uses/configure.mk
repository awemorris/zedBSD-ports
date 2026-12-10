# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=configure: a configure script in WRKSRC (autoconf's, or a project's
# own such as zlib's), run with the compilers and flags of Mk/port.mk and
# --prefix=PREFIX.  GNU_CONFIGURE=yes adds the options every autoconf
# script takes (no static libraries, no NLS), and first teaches the tree's
# config.guess, config.sub and libtool the name zedBSD
# (Mk/scripts/autotools.sh).

CONFIGURE_SCRIPT ?= configure
GNU_CONFIGURE ?=
ifeq ($(GNU_CONFIGURE),yes)
CONFIGURE_ARGS += --disable-static --disable-nls
CONFIGURE_FIXUP = sh '$(SCRIPTSDIR)/autotools.sh' '$(WRKSRC)' &&
endif
CONFIGURE_FIXUP ?=
CONFIGURE_CMD = $(CONFIGURE_FIXUP) cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	sh ./$(CONFIGURE_SCRIPT) --prefix='$(PREFIX)' $(CONFIGURE_ARGS)
