# zedBSD-ports: sysutils/coreutils
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The GNU core utilities.  The programs are installed with a g prefix
# (gls, gcp, ...) so that they do not replace the base system's.

PORTNAME = coreutils
DISTVERSION = 9.12
COMMENT = GNU core utilities
WWW = https://www.gnu.org/software/coreutils/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/coreutils/
DISTFILES = coreutils-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --program-prefix=g --disable-nls --without-selinux \
	--without-libgmp --disable-acl --disable-xattr --disable-libcap \
	gl_cv_func_fflush_stdin=yes

STAGE_REMOVE = share/info share/man share/locale

include ../../Mk/port.mk
