# zedBSD-ports: devel/gperf
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU gperf, the perfect hash function generator.  The ports that build
# with it (fontconfig, for one) run it while they build.  It is C++, so it
# links the LLVM C++ library (devel/libcxx).

PORTNAME = gperf
DISTVERSION = 3.3
COMMENT = Perfect hash function generator
WWW = https://www.gnu.org/software/gperf/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/gperf/ https://ftpmirror.gnu.org/gperf/

USES = configure gmake cxx
GNU_CONFIGURE = yes

# The info manual's directory file, which a later install would overwrite.
STAGE_REMOVE = share/info/dir

include ../../Mk/port.mk
