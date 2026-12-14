# zedBSD-ports: devel/git
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Git, the distributed version control system (PREFIX/bin/git and its
# commands in PREFIX/libexec/git-core).  Its own Makefile is used (it needs
# GNU make); there is no configure step.
#
# HTTP(S) remotes: libcurl (ftp/curl) over the OpenSSL port, with expat for
# the WebDAV push.  grep -P: PCRE2.  The scripts that are Perl (git add -p
# helpers, send-email, svn) run on lang/perl5.  What is not made: the
# translations (gettext is not a port yet), Tcl/Tk (gitk, git-gui), the
# Python helpers, the Rust parts (no Rust compiler yet) and the manual pages
# (they need asciidoc).

PORTNAME = git
DISTVERSION = 2.56.1
COMMENT = Distributed version control system
WWW = https://git-scm.com/
LICENSE = GPL-2.0-only
LICENSE_FILE = COPYING

MASTER_SITES = https://mirrors.edge.kernel.org/pub/software/scm/git/

USES = gmake
LIB_DEPENDS = lib/libz.so:archivers/zlib lib/libcurl.so:ftp/curl \
	lib/libexpat.so:textproc/expat lib/libpcre2-8.so:devel/pcre2 \
	lib/libssl.so:security/openssl
RUN_DEPENDS = bin/perl:lang/perl5
BUILD_DEPENDS = bin/msgfmt:devel/gettext

# Git's Makefile sets its own CC, CFLAGS and LDFLAGS: they are passed on the
# command line.  AR is llvm-ar: the base ar keeps one of two members of the same
# name (reftable/tree.o and tree.o) when it makes an archive.
MAKE_ARGS = prefix='$(PREFIX)' CC='$(CC)' CFLAGS='$(CFLAGS) $(ZPORTS_CPPFLAGS)' \
	LDFLAGS='$(ZPORTS_LDFLAGS)' CURLDIR='$(LOCALBASE)' EXPATDIR='$(LOCALBASE)' \
	OPENSSLDIR='$(LOCALBASE)' ZLIB_PATH='$(LOCALBASE)' \
	USE_LIBPCRE2=1 LIBPCREDIR='$(LOCALBASE)' \
	PERL_PATH='$(PREFIX)/bin/perl' \
	LIBC_CONTAINS_LIBINTL=YesPlease NO_TCLTK=1 NO_PYTHON=1 NO_INSTALL_HARDLINKS=1 HAVE_DEV_TTY=1 NO_RUST=1 CURL_LIBCURL=-lcurl \
	SHELL_PATH=/bin/sh

STAGE_REMOVE = share/git-gui share/gitk share/gitweb share/locale

include ../../Mk/port.mk
