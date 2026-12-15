# zedBSD-ports: devel/boost-libs
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Boost: all the headers (PREFIX/include/boost), the CMake package files and
# the shared libraries of the compiled libraries in BOOST_LIBRARIES, built
# by b2 with clang (release, multi-threaded, shared).  Boost.Iostreams has
# zlib and no bzip2, lzma or zstd; Boost.Python, Boost.MPI, Boost.Locale
# (ICU) and Boost.Context (assembler of each ABI) are not built.
#
# b2 builds itself first (bootstrap.sh) and runs, so the port is made on
# zedBSD itself.

PORTNAME = boost-libs
DISTVERSION = 1.93.0
COMMENT = Free portable C++ libraries
WWW = https://www.boost.org/
LICENSE = BSL-1.0
LICENSE_FILE = LICENSE_1_0.txt

MASTER_SITES = https://archives.boost.io/release/$(DISTVERSION)/source/
DISTFILES = boost_1_93_0.tar.bz2
WRKSRC = $(WRKDIR)/boost_1_93_0

CROSS_BUILD = no

USES = cxx
LIB_DEPENDS += lib/libz.so:archivers/zlib

BOOST_LIBRARIES = atomic,charconv,chrono,container,date_time,filesystem,graph,iostreams,json,nowide,program_options,random,regex,serialization,system,thread,timer,url,wave
B2_ARGS = -j$(MAKE_JOBS) -d1 --user-config='$(FILESDIR)/user-config.jam' toolset=clang variant=release link=shared \
	threading=multi runtime-link=shared -sNO_BZIP2=1 -sNO_LZMA=1 -sNO_ZSTD=1 \
	-sZLIB_INCLUDE='$(LOCALBASE)/include' -sZLIB_LIBRARY_PATH='$(LOCALBASE)/lib' \
	cflags='$(CFLAGS)' cxxflags='$(CFLAGS)' \
	linkflags='-L$(LOCALBASE)/lib -Wl,-rpath,$(PREFIX)/lib'

CONFIGURE_SCRIPT = bootstrap.sh
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) sh ./bootstrap.sh \
	--with-toolset=clang --without-icu --prefix='$(PREFIX)' --with-libraries=$(BOOST_LIBRARIES)
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) ./b2 $(B2_ARGS) stage
STAGE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) ./b2 $(B2_ARGS) \
	--prefix='$(STAGEDIR)$(PREFIX)' install

include ../../Mk/port.mk
