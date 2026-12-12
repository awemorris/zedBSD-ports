# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

#
# Cross building: the settings that differ when the ports are built on
# another system (the host) for zedBSD.  Mk/port.mk reads the top Makefile,
# which includes this file only when a cross build is asked for, with
#
#	make ZEDBSD_CROSS_ENV=<zedBSD tree>/build/<platform>/cross/environment.sh
#
# (the file is made in the zedBSD tree by `make PLATFORM=<platform> cross-env`,
# after toolchain-cached and sysroot; older trees wrote it in
# build/<platform>/packages/toolchain/)
# (or the same variable in the environment), or when ZEDBSD_CROSS_TRIPLE is
# already set in the environment (as the environment file itself leaves
# it, after being sourced).  Without either, nothing here is read and a
# port builds natively, exactly as before.
#
# The environment file is the one the zedBSD tree writes for its own cross
# builds: shell assignments of CC, CXX, LD, AR, RANLIB, NM, OBJCOPY,
# OBJDUMP, STRIP, READELF, ZEDBSD_CROSS_TRIPLE, ZEDBSD_CROSS_SYSROOT,
# ZEDBSD_CROSS_CMAKE_TOOLCHAIN and ZEDBSD_CROSS_AUTOCONF_CACHE.  It is read
# here by sourcing it in a shell (once for each name; the file is shell, so
# the shell is its reader), and each name takes the file's value unless it
# is set on the make command line.  This is GNU make's file: the host's
# make runs it, and the base make of zedBSD never reads it.
#
# What a cross build is:
#
#   - The programs of the build (compilers and binutils) are the file's.
#   - The host's own tools do the rest: curl fetches, tar and gzip pack, and
#     sha256sum sums; a port's BUILD_DEPENDS programs (gmake, cmake, ninja,
#     pkgconf...) are the host's, found on PATH, and are never built or
#     installed here.
#   - The libraries a port needs for zedBSD (LIB_DEPENDS and the BUILD_DEPENDS
#     that are not programs) are built by their ports for zedBSD and
#     installed into CROSS_DEPENDS_ROOT (default
#     WRKDIRPREFIX/ARCH/localbase), not the host and not the zedBSD sysroot.
#   - install and uninstall write DESTDIR only; without one they stop.
#   - ABI (what +META and the INDEX say a package was built for) is
#     zedbsd:MAJOR of the target's release, not of the host's uname -r.  The
#     release is the VERSION of the zedBSD tree's top Makefile (the kernel
#     reports it as kern.osrelease, which is what uname -r prints on
#     zedBSD), found from ZEDBSD_CROSS_SYSROOT (the tree is the path before
#     /build/).  ABI=zedbsd:N on the command line or in the environment
#     replaces it, and is required when the tree cannot be found.
#

ZPORTS_CROSS := yes

# The values of the environment file, and the names that are taken from it.
ZPORTS_CROSS_NAMES := CC CXX LD AR RANLIB NM OBJCOPY OBJDUMP STRIP READELF \
	ZEDBSD_CROSS_TRIPLE ZEDBSD_CROSS_SYSROOT ZEDBSD_CROSS_CMAKE_TOOLCHAIN \
	ZEDBSD_CROSS_AUTOCONF_CACHE

ifneq ($(strip $(ZEDBSD_CROSS_ENV)),)
ifeq ($(wildcard $(ZEDBSD_CROSS_ENV)),)
$(error ZEDBSD_CROSS_ENV: no such file: $(ZEDBSD_CROSS_ENV))
endif
ZPORTS_CROSS_ENVFILE := $(abspath $(ZEDBSD_CROSS_ENV))
# The value of the name $(1) in the environment file ('.' is sh's include).
ZPORTS_CROSS_GET = $(shell . '$(ZPORTS_CROSS_ENVFILE)' && printf '%s' "$${$(1)}")
$(foreach name,$(ZPORTS_CROSS_NAMES),\
	$(if $(filter command line,$(origin $(name))),,\
		$(eval $(name) := $(call ZPORTS_CROSS_GET,$(name)))))
else
# Only ZEDBSD_CROSS_TRIPLE says so: the compilers must be in the
# environment too, or the host's compiler would build for the host.
ifeq ($(filter-out default undefined,$(origin CC)),)
$(error ZEDBSD_CROSS_TRIPLE is set but CC is not: set ZEDBSD_CROSS_ENV to the environment file)
endif
endif

ifeq ($(strip $(ZEDBSD_CROSS_TRIPLE)),)
$(error ZEDBSD_CROSS_TRIPLE is empty: ZEDBSD_CROSS_ENV is not an environment file of the zedBSD cross toolchain)
endif

# ARCH (the name of the packages directory, as uname -m on zedBSD prints
# it) from the first word of the triple.
ZPORTS_CROSS_CPU := $(firstword $(subst -, ,$(ZEDBSD_CROSS_TRIPLE)))
ZPORTS_ARCH_x86_64 := x86_64
ZPORTS_ARCH_aarch64 := aarch64
ZPORTS_ARCH_riscv64 := riscv64
ifeq ($(ZPORTS_ARCH_$(ZPORTS_CROSS_CPU)),)
$(error no ARCH for the triple $(ZEDBSD_CROSS_TRIPLE) (x86_64, aarch64 and riscv64 are known))
endif
ifeq ($(filter command line,$(origin ARCH)),)
ARCH := $(ZPORTS_ARCH_$(ZPORTS_CROSS_CPU))
endif

# ABI is the target's: the major number of the zedBSD release (the VERSION
# of the tree's top Makefile).  A value set on the command line or in the
# environment is kept.
ifeq ($(filter command line environment,$(origin ABI)),)
ZPORTS_CROSS_TREE := $(firstword $(subst /build/, ,$(ZEDBSD_CROSS_SYSROOT)/))
ZPORTS_CROSS_MAJOR := $(shell sed -n 's/^VERSION[ 	]*:*=[ 	]*\([0-9][0-9]*\)\..*/\1/p' '$(ZPORTS_CROSS_TREE)/Makefile' 2>/dev/null | head -n 1)
ifeq ($(strip $(ZPORTS_CROSS_MAJOR)),)
$(error cannot find the release of the zedBSD tree ($(ZPORTS_CROSS_TREE)/Makefile VERSION): set ABI=zedbsd:N, N being the major number of the release)
endif
ABI := zedbsd:$(ZPORTS_CROSS_MAJOR)
endif

# The host's tools in place of the base system's.  distfiles.sh runs the
# fetch program as `FETCH -o FILE URL`, which curl takes as it is.
FETCH ?= curl -fsSL
SHA256 ?= sha256sum
PAX ?= sh $(PORTSDIR)/Mk/scripts/hostpax.sh
GZIP ?= gzip
CC_FOR_BUILD ?= cc
