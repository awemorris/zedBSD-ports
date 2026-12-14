# zedBSD-ports: archivers/zip
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Info-ZIP zip (PREFIX/bin/zip, zipcloak, zipnote, zipsplit).  Upstream's
# unix/Makefile through the "generic" target; bzip2 support is left off.

PORTNAME = zip
DISTVERSION = 3.0
COMMENT = Info-ZIP archiver
WWW = https://infozip.sourceforge.net/Zip.html
LICENSE = Info-ZIP
LICENSE_FILE = LICENSE

MASTER_SITES = https://downloads.sourceforge.net/infozip/
DISTFILES = zip30.tar.gz
WRKSRC = $(WRKDIR)/zip30

ZIP_FLAGS = CC='$(CC)' CPP='$(CC) -E' AS='$(CC) -c' \
	CFLAGS='-O2 -I. -DUNIX -DUIDGID_NOT_16BIT -DLARGE_FILE_SUPPORT -DUNICODE_SUPPORT -DHAVE_DIRENT_H -Wno-implicit-function-declaration -Wno-deprecated-non-prototype -Wno-implicit-int -Wno-int-conversion $(ZPORTS_CPPFLAGS)' \
	LFLAGS1='$(ZPORTS_LDFLAGS)' LFLAGS2='' \
	prefix='$(STAGEDIR)$(PREFIX)' MANDIR='$(STAGEDIR)$(PREFIX)/share/man/man1'
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(ZIP_FLAGS) generic
STAGE_CMD = cd '$(WRKSRC)' && mkdir -p '$(STAGEDIR)$(PREFIX)/bin' '$(STAGEDIR)$(PREFIX)/share/man/man1' && \
	env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(ZIP_FLAGS) install

include ../../Mk/port.mk
