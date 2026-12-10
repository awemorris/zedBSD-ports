# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=cmake: CMake and Ninja are ports (devel/cmake, devel/ninja).  The
# tree is configured in WRKDIR/build.
CMAKE_ARGS ?=
CMAKE_BUILD_DIR := $(WRKDIR)/build
BUILD_DEPENDS += $(LOCALBASE)/bin/cmake:devel/cmake $(LOCALBASE)/bin/ninja:devel/ninja
CONFIGURE_SCRIPT := CMakeLists.txt
CONFIGURE_CMD = env $(ZPORTS_ENV) $(CONFIGURE_ENV) $(LOCALBASE)/bin/cmake \
	-S '$(WRKSRC)' -B '$(CMAKE_BUILD_DIR)' -G Ninja \
	-DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX='$(PREFIX)' \
	-DCMAKE_INSTALL_RPATH='$(PREFIX)/lib' $(CMAKE_ARGS)
BUILD_CMD = env $(MAKE_ENV) $(LOCALBASE)/bin/ninja -C '$(CMAKE_BUILD_DIR)' -j $(MAKE_JOBS)
STAGE_CMD = env DESTDIR='$(STAGEDIR)' $(LOCALBASE)/bin/ninja -C '$(CMAKE_BUILD_DIR)' install
