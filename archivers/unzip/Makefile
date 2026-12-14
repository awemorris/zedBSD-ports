# zedBSD-ports: archivers/unzip
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Info-ZIP unzip (PREFIX/bin/unzip, zipinfo, funzip, unzipsfx, zipgrep).
# Upstream's unix/Makefile through the "generic" target.

PORTNAME = unzip
DISTVERSION = 6.0
COMMENT = Info-ZIP extractor
WWW = https://infozip.sourceforge.net/UnZip.html
LICENSE = Info-ZIP
LICENSE_FILE = LICENSE

MASTER_SITES = https://downloads.sourceforge.net/infozip/
DISTFILES = unzip60.tar.gz
WRKSRC = $(WRKDIR)/unzip60

UNZIP_FLAGS = CC='$(CC)' LD='$(CC)' AS='$(CC) -c' \
	CF='-O2 -I. -DUNIX -DLARGE_FILE_SUPPORT -DUNICODE_SUPPORT -DNO_LCHMOD -DUSE_UNSHRINK -Wno-implicit-function-declaration -Wno-deprecated-non-prototype -Wno-implicit-int -Wno-int-conversion -Wno-incompatible-pointer-types $(ZPORTS_CPPFLAGS)' \
	LF2='$(ZPORTS_LDFLAGS)' \
	prefix='$(STAGEDIR)$(PREFIX)' MANDIR='$(STAGEDIR)$(PREFIX)/share/man/man1'
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(UNZIP_FLAGS) generic
STAGE_CMD = cd '$(WRKSRC)' && mkdir -p '$(STAGEDIR)$(PREFIX)/bin' '$(STAGEDIR)$(PREFIX)/share/man/man1' && \
	env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(UNZIP_FLAGS) install

include ../../Mk/port.mk
