# zedBSD-ports: devel/pcre2
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# PCRE2, the Perl-compatible regular expression library: the 8-bit library
# with Unicode support.  GLib's regular expressions (GRegex) are built on it.
#
# Mk/scripts/autotools.sh teaches the tree's libtool the name zedBSD, so
# the upstream configure is used.

PORTNAME = pcre2
DISTVERSION = 10.49
COMMENT = Perl-compatible regular expression library
WWW = https://www.pcre.org/
LICENSE = BSD-3-Clause WITH PCRE2-exception
LICENSE_FILE = LICENCE.md

MASTER_SITES = https://github.com/PCRE2Project/pcre2/releases/download/pcre2-$(DISTVERSION)/

USES = configure gmake
GNU_CONFIGURE = yes
# The 8-bit library (and its POSIX wrapper) with Unicode, and no JIT (which
# needs memory that is both writable and executable).  Symbol versioning is
# off: the loader does not read it.
CONFIGURE_ARGS = --disable-pcre2-16 --disable-pcre2-32 --disable-jit \
	--disable-symvers

# libtool does not know how to check what a library links to on zedBSD, and
# without this it drops the libraries a library needs from its NEEDED entries
# and builds no shared library at all when it is given -no-undefined.
CONFIGURE_ENV = lt_cv_deplibs_check_method=pass_all

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
