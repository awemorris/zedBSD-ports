# zedBSD-ports: misc/less
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# less, the terminal pager (PREFIX/bin/less, lesskey, lessecho).  The curses
# library of the base system is used for the terminal.

PORTNAME = less
DISTVERSION = 710
COMMENT = Terminal pager
WWW = https://www.greenwoodsoftware.com/less/
LICENSE = GPL-3.0-or-later OR BSD-2-Clause
LICENSE_FILE = LICENSE

MASTER_SITES = https://www.greenwoodsoftware.com/less/

USES = configure gmake
CONFIGURE_ARGS = --with-regex=posix

include ../../Mk/port.mk
