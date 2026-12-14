# zedBSD-ports: sysutils/tree
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# tree, the recursive directory listing (PREFIX/bin/tree).  Upstream's own
# Makefile; the settings come on the command line.

PORTNAME = tree
DISTVERSION = 2.3.2
COMMENT = Recursive directory listing command
WWW = https://oldmanprogrammer.net/source.php?dir=projects/tree
LICENSE = GPL-2.0-or-later
LICENSE_FILE = LICENSE

MASTER_SITES = https://oldmanprogrammer.net/tar/tree/
DISTFILES = tree-$(DISTVERSION).tgz
WRKSRC = $(WRKDIR)/tree-$(DISTVERSION)

TREE_FLAGS = CC='$(CC)' CFLAGS='$(CFLAGS) $(ZPORTS_CPPFLAGS) -include $(PORTSDIR)/Mk/files/zedbsd-compat.h' LDFLAGS='$(ZPORTS_LDFLAGS)' \
	DESTDIR='$(STAGEDIR)$(PREFIX)/bin' MANDIR='$(STAGEDIR)$(PREFIX)/share/man'
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) $(TREE_FLAGS)
STAGE_CMD = cd '$(WRKSRC)' && mkdir -p '$(STAGEDIR)$(PREFIX)/bin' '$(STAGEDIR)$(PREFIX)/share/man/man1' && \
	env $(ZPORTS_ENV) $(MAKE_CMD) $(TREE_FLAGS) install

STAGE_REMOVE = share/man

include ../../Mk/port.mk
