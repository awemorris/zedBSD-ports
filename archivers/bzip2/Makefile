# zedBSD-ports: archivers/bzip2
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# bzip2 and libbz2.  A bootstrap port (plan/ws418): the base system does
# not read .bz2, and Python's bz2 module is built against this.
#
# bzip2 has no configure; its Makefiles are plain and the base make runs
# them.  Makefile-libbz2_so makes the shared library and bzip2-shared, a
# bzip2 that uses it; the port installs those (files/stage.sh), not the
# static library and programs of the upstream install.

PORTNAME = bzip2
DISTVERSION = 1.0.8
COMMENT = Block-sorting file compressor
WWW = https://sourceware.org/bzip2/
LICENSE = bzip2-1.0.6
LICENSE_FILE = LICENSE

MASTER_SITES = https://sourceware.org/pub/bzip2/ \
	https://www.sourceware.org/pub/bzip2/

BZIP2_CFLAGS = -fPIC -Wall -Winline $(CFLAGS) -D_FILE_OFFSET_BITS=64
BUILD_CMD = cd '$(WRKSRC)' && \
	$(MAKE_CMD) -f Makefile-libbz2_so CC='$(CC)' CFLAGS='$(BZIP2_CFLAGS)' \
		LDFLAGS='$(ZPORTS_LDFLAGS)' && \
	$(MAKE_CMD) bzip2recover CC='$(CC)' CFLAGS='$(BZIP2_CFLAGS)' \
		LDFLAGS='$(ZPORTS_LDFLAGS)'
STAGE_CMD = sh '$(FILESDIR)/stage.sh' '$(WRKSRC)' '$(STAGEDIR)$(PREFIX)' \
	'$(DISTVERSION)' '$(PREFIX)'

include ../../Mk/port.mk
