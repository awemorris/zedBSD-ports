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
# The tarball ships no license file (public domain).
LICENSE_FILE =

MASTER_SITES = https://www.sqlite.org/2026/
DISTFILES = sqlite-autoconf-3550000.tar.gz
WRKSRC = $(WRKDIR)/sqlite-autoconf-3550000

# Its configure is autosetup's, not autoconf's: no config.guess to teach, and
# the system is named here.
USES = configure gmake
CONFIGURE_ARGS = --build=x86_64-unknown-freebsd14 --disable-readline --enable-threadsafe \
	--disable-static

STAGE_REMOVE = lib/*.la share/man

include ../../Mk/port.mk
