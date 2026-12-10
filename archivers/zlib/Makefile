# zedBSD-ports: archivers/zlib
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The upstream zlib, for the ports that build against it.  The base
# system's own programs use libz-compat (/lib/libz-compat.so,
# <compat/zlib/zlib.h>), which this does not replace: this installs
# libz.so.1 and zlib.h under PREFIX.
#
# The reference port of the tree (plan/ws418): zlib's own configure (not
# autoconf) and Makefile, built with the base system's make.

PORTNAME = zlib
DISTVERSION = 1.3.2
COMMENT = Lossless data-compression library
WWW = https://zlib.net/
LICENSE = Zlib
LICENSE_FILE = LICENSE

# The .tar.gz: the base system reads gzip (Mk/bootstrap), not xz.
MASTER_SITES = https://github.com/madler/zlib/releases/download/v$(DISTVERSION)/ \
	https://zlib.net/fossils/

USES = configure
CONFIGURE_ARGS = --shared
# zedBSD is matched as a BSD, whose link line adds zlib.map as a version
# script; the loader does not read symbol versions, so the shared library
# is linked without one.
CONFIGURE_ENV = LDSHARED='$(CC) -shared -Wl,-soname,libz.so.1'

# Only the shared library, as in the base system's packages: a static
# libz.a would let a program take zlib in without anyone seeing it.
STAGE_REMOVE = lib/libz.a

include ../../Mk/port.mk
