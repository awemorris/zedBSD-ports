# zedBSD-ports: sysutils/tmux
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# tmux, the terminal multiplexer, on libevent and the terminal library of
# zedBSD (libcurses).

PORTNAME = tmux
DISTVERSION = 3.8a
COMMENT = Terminal multiplexer
WWW = https://tmux.github.io/
LICENSE = ISC
LICENSE_FILE = COPYING

MASTER_SITES = https://github.com/tmux/tmux/releases/download/$(DISTVERSION)/

# The legacy ECHOKE flag is not in zedBSD's <termios.h>.
CPPFLAGS = -DECHOKE=0

USES = configure gmake
GNU_CONFIGURE = yes
BUILD_DEPENDS = $(LOCALBASE)/bin/bison:devel/bison
LIB_DEPENDS = lib/libevent.so:devel/libevent
CONFIGURE_ARGS = --disable-utf8proc YACC='bison -y'

STAGE_REMOVE = share/man

include ../../Mk/port.mk
