# zedBSD-ports: net/rsync
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# rsync, the incremental file copier (PREFIX/bin/rsync).  The optional
# compressors, the hash libraries, ACLs, extended attributes and the
# documentation tools (which need python) are left off; zlib is the one
# dependency.  Daemon mode and the ssh transport work.

PORTNAME = rsync
DISTVERSION = 3.4.1
COMMENT = Fast incremental file transfer
WWW = https://rsync.samba.org/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://download.samba.org/pub/rsync/src/

LIB_DEPENDS = lib/libz.so:archivers/zlib

GNU_CONFIGURE = yes
USES = configure gmake
CONFIGURE_ARGS = --disable-xxhash --disable-zstd --disable-lz4 --disable-openssl \
	--disable-acl-support --disable-xattr-support --disable-iconv \
	--disable-md2man --with-included-popt --with-included-zlib=no \
	--without-rrsync

# zedBSD has no major, minor or makedev (see the header).
CPPFLAGS = -DZEDBSD_COMPAT_DEVNUM -include $(PORTSDIR)/Mk/files/zedbsd-compat.h

include ../../Mk/port.mk
