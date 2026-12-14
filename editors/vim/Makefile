# zedBSD-ports: editors/vim
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Vim with the huge feature set, the terminal version only (no GUI, no X11),
# and no scripting-language interfaces.

PORTNAME = vim
DISTVERSION = 9.2.1514
COMMENT = Vi IMproved text editor
WWW = https://www.vim.org/
LICENSE = Vim
LICENSE_FILE = LICENSE

MASTER_SITES = https://github.com/vim/vim/archive/refs/tags/
DISTFILES = v$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/vim-$(DISTVERSION)

USES = configure gmake
CONFIGURE_ARGS = --with-features=huge --without-x --disable-gui --disable-nls \
	--disable-selinux --disable-gpm --disable-sysmouse --disable-acl \
	--with-tlib=curses --disable-canberra

STAGE_REMOVE = share/man share/vim/vim92/lang share/applications share/icons

include ../../Mk/port.mk
