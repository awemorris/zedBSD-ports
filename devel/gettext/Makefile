# zedBSD-ports: devel/gettext
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU gettext-tools: xgettext, msgfmt, msgmerge, msgcat, ... and the
# libgettextlib/libgettextsrc libraries they use.  The runtime in zedBSD's libc
# is the base system's, so libintl, the Java, C#, Emacs and Git helpers and the
# documentation are not built.

PORTNAME = gettext
DISTVERSION = 1.0
COMMENT = GNU gettext tools
WWW = https://www.gnu.org/software/gettext/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/gettext/
DISTFILES = gettext-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-nls --disable-java --disable-csharp --disable-native-java \
	--without-emacs --without-git --without-cvs --disable-openmp --disable-curses \
	--without-included-libxml --without-included-libunistring --without-included-libcroco \
	--without-included-glib --disable-static gl_cv_func_fflush_stdin=yes \
	am_cv_func_iconv_works=yes

STAGE_REMOVE = share/doc share/info share/man share/locale lib/*.la

include ../../Mk/port.mk
