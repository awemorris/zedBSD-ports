# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=configure: a configure script in WRKSRC (autoconf's, or a project's
# own such as zlib's), run with the compilers and flags of Mk/port.mk and
# --prefix=PREFIX.  GNU_CONFIGURE=yes adds the options every autoconf
# script takes (no static libraries, no NLS), and first teaches the tree's
# config.guess, config.sub and libtool the name zedBSD
# (Mk/scripts/autotools.sh).  In a cross build (Mk/host.mk) it also gives
# --host=TRIPLE and --build=(this machine, from the tree's config.guess, or
# the host compiler's -dumpmachine; Mk/scripts/buildtriple.sh), and the
# cache of what the zedBSD libc has is read as CONFIG_SITE.
#
# libtool is told to accept what a library links to without checking it
# (lt_cv_deplibs_check_method=pass_all).  libtool has no way to check a
# library on a system it does not know, so its answer there is "unknown": it
# then drops the libraries a library needs from its NEEDED entries and builds
# no shared library at all when it is given -no-undefined.

CONFIGURE_SCRIPT ?= configure
GNU_CONFIGURE ?=
ifeq ($(GNU_CONFIGURE),yes)
CONFIGURE_ARGS += --disable-static --disable-nls
CONFIGURE_ENV += lt_cv_deplibs_check_method=pass_all
ifdef ZPORTS_CROSS
CONFIGURE_ARGS += --host='$(ZEDBSD_CROSS_TRIPLE)' \
	--build="$$(sh '$(SCRIPTSDIR)/buildtriple.sh' '$(WRKSRC)' '$(CC_FOR_BUILD)')"
ifneq ($(strip $(ZEDBSD_CROSS_AUTOCONF_CACHE)),)
CONFIGURE_ENV += CONFIG_SITE='$(ZEDBSD_CROSS_AUTOCONF_CACHE)'
endif
endif
CONFIGURE_FIXUP = sh '$(SCRIPTSDIR)/autotools.sh' '$(WRKSRC)' &&
endif
CONFIGURE_FIXUP ?=
CONFIGURE_CMD = $(CONFIGURE_FIXUP) cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(CONFIGURE_ENV) \
	sh ./$(CONFIGURE_SCRIPT) --prefix='$(PREFIX)' $(CONFIGURE_ARGS)
