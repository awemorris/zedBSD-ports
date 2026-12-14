# zedBSD-ports: shells/bash
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU Bash (PREFIX/bin/bash).  Line editing is its own readline, on the
# terminal library of zedBSD (libcurses); the malloc is the system's.

PORTNAME = bash
DISTVERSION = 5.3
COMMENT = GNU Bourne-Again shell
WWW = https://www.gnu.org/software/bash/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/bash/

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --without-bash-malloc --disable-nls --with-curses
# readline defines PC, UP and BC itself; libcurses.a defines them too.
CFLAGS = -O2 -fcommon

STAGE_REMOVE = share/info share/man share/doc share/locale lib/bash

include ../../Mk/port.mk
