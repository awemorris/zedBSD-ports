# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=cmake: CMake and Ninja are ports (devel/cmake, devel/ninja).  The
# tree is configured in WRKDIR/build.  In a cross build (Mk/host.mk) they are
# the host's cmake and ninja, and the configure is given the zedBSD toolchain
# file, a copy of which adds the libraries of CROSS_DEPENDS_ROOT to where
# cmake looks.  The toolchain file does not name the system prefix cmake
# looks in (/usr, which is the sysroot's), so the configure is told it.
CMAKE_ARGS ?=
CMAKE_BUILD_DIR := $(WRKDIR)/build
BUILD_DEPENDS += $(LOCALBASE)/bin/cmake:devel/cmake $(LOCALBASE)/bin/ninja:devel/ninja
ifdef ZPORTS_CROSS
CMAKE_BIN := cmake
NINJA_BIN := ninja
CMAKE_TOOLCHAIN_FILE := $(WRKDIR)/zedbsd-ports-toolchain.cmake
CMAKE_ARGS += -DCMAKE_TOOLCHAIN_FILE='$(CMAKE_TOOLCHAIN_FILE)' \
	-DCMAKE_PREFIX_PATH='$(ZPORTS_DEPSBASE)' -DCMAKE_SYSTEM_PREFIX_PATH=/usr
CMAKE_NOTHING :=
CMAKE_SPACE := $(CMAKE_NOTHING) $(CMAKE_NOTHING)
CMAKE_PREPARE := { $(if $(strip $(ZEDBSD_CROSS_CMAKE_TOOLCHAIN)),printf 'include("%s")\n' '$(ZEDBSD_CROSS_CMAKE_TOOLCHAIN)';) \
	printf 'list(APPEND CMAKE_FIND_ROOT_PATH "%s")\n' '$(CROSS_DEPENDS_ROOT)'; \
	} > '$(CMAKE_TOOLCHAIN_FILE)' &&$(CMAKE_SPACE)
else
CMAKE_BIN := $(LOCALBASE)/bin/cmake
NINJA_BIN := $(LOCALBASE)/bin/ninja
endif
CONFIGURE_SCRIPT := CMakeLists.txt
CONFIGURE_CMD = $(CMAKE_PREPARE)env $(ZPORTS_ENV) $(CONFIGURE_ENV) $(CMAKE_BIN) \
	-S '$(WRKSRC)' -B '$(CMAKE_BUILD_DIR)' -G Ninja \
	-DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX='$(PREFIX)' \
	-DCMAKE_INSTALL_RPATH='$(PREFIX)/lib' $(CMAKE_ARGS)
BUILD_CMD = env $(MAKE_ENV) $(NINJA_BIN) -C '$(CMAKE_BUILD_DIR)' -j $(MAKE_JOBS)
STAGE_CMD = env DESTDIR='$(STAGEDIR)' $(NINJA_BIN) -C '$(CMAKE_BUILD_DIR)' install
