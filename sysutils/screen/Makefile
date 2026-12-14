# zedBSD-ports: sysutils/screen
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU Screen, the terminal multiplexer.

PORTNAME = screen
DISTVERSION = 5.0.3
COMMENT = Terminal multiplexer
WWW = https://www.gnu.org/software/screen/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/screen/

# The legacy S_IREAD, S_IWRITE and S_IEXEC are not in zedBSD's <sys/stat.h>.
# _PWD_H picks the shadow-password code (getspnam), and utimes is declared.
CPPFLAGS = -DS_IREAD=0400 -DS_IWRITE=0200 -DS_IEXEC=0100 -D_PWD_H \
	-DHAVE_UTIMES -DTIOCCONS=0 -include strings.h

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-pam

STAGE_REMOVE = share/info share/man

include ../../Mk/port.mk
