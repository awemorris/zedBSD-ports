# zedBSD-ports: databases/sqlite3
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# SQLite, the embedded SQL database: the library, its header and the
# sqlite3 shell (PREFIX/bin/sqlite3).  The shell's line editing (readline) is
# off.  Its tarball is the "autoconf amalgamation".

PORTNAME = sqlite3
DISTVERSION = 3.55.0
COMMENT = Embedded SQL database
WWW = https://www.sqlite.org/
LICENSE = blessing
LICENSE_FILE = LICENSE.md

MASTER_SITES = https://www.sqlite.org/2026/
DISTFILES = sqlite-autoconf-3550000.tar.gz
WRKSRC = $(WRKDIR)/sqlite-autoconf-3550000

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-readline --enable-threadsafe --disable-static

STAGE_REMOVE = lib/*.la share/man

include ../../Mk/port.mk
