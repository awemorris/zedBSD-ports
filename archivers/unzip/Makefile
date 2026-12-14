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

# The tarball's own `generic` target guesses the system with test programs
# from the 1990s that a current compiler refuses; the flags are given here
# instead (the header is for isatty).
UNZIP_FLAGS = CC='$(CC)' LD='$(CC)' AS='$(CC) -c' CFLAGS='-O2' \
	LOC='-DLARGE_FILE_SUPPORT -DUNICODE_SUPPORT -DHAVE_DIRENT_H -DHAVE_TERMIOS_H -DNO_LCHMOD -DUSE_UNSHRINK -include unistd.h -include string.h -Wno-implicit-function-declaration -Wno-deprecated-non-prototype -Wno-implicit-int -Wno-int-conversion -Wno-incompatible-pointer-types $(ZPORTS_CPPFLAGS)' \
	LF2='$(ZPORTS_LDFLAGS)' \
	prefix='$(STAGEDIR)$(PREFIX)' MANDIR='$(STAGEDIR)$(PREFIX)/share/man/man1'
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(UNZIP_FLAGS) unzips
STAGE_CMD = cd '$(WRKSRC)' && mkdir -p '$(STAGEDIR)$(PREFIX)/bin' '$(STAGEDIR)$(PREFIX)/share/man/man1' && \
	env $(ZPORTS_ENV) $(MAKE_CMD) -f unix/Makefile $(UNZIP_FLAGS) install

include ../../Mk/port.mk
