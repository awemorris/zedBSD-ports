# zedBSD-ports: textproc/expat
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Expat, the XML parser library, and xmlwf, its well-formedness checker.
# Python's pyexpat, fontconfig and others build against it.
#
# Mk/scripts/autotools.sh teaches the tree's libtool the name zedBSD, so
# the upstream configure is used.

PORTNAME = expat
DISTVERSION = 2.11.0
COMMENT = XML parser library
WWW = https://libexpat.github.io/
LICENSE = MIT
LICENSE_FILE = COPYING

# The .tar.gz: the base system reads gzip, not xz.
MASTER_SITES = https://github.com/libexpat/libexpat/releases/download/R_$(subst .,_,$(DISTVERSION))/ \
	https://downloads.sourceforge.net/project/expat/expat/$(DISTVERSION)/

USES = configure gmake
GNU_CONFIGURE = yes
# Symbol versioning stays off: the loader does not read it.  The manual
# page needs docbook2X; the examples and tests are not built.
CONFIGURE_ARGS = --without-docbook --without-examples --without-tests \
	--disable-symbol-versioning

# libtool does not know how to check what a library links to on zedBSD, and
# without this it drops the libraries a library needs from its NEEDED entries
# and builds no shared library at all when it is given -no-undefined.
CONFIGURE_ENV = lt_cv_deplibs_check_method=pass_all

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
