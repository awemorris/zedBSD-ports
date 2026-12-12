# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=meson: Meson (devel/meson, on lang/python3) and Ninja are ports.
# The tree is configured in WRKDIR/build.  (Not cross-built: Mk/host.mk.)
MESON_ARGS ?=
MESON_BUILD_DIR := $(WRKDIR)/build
BUILD_DEPENDS += $(LOCALBASE)/bin/meson:devel/meson $(LOCALBASE)/bin/ninja:devel/ninja
CONFIGURE_SCRIPT := meson.build
CONFIGURE_CMD = env $(ZPORTS_ENV) $(CONFIGURE_ENV) $(LOCALBASE)/bin/meson setup \
	'$(MESON_BUILD_DIR)' '$(WRKSRC)' --prefix='$(PREFIX)' --libdir=lib \
	--buildtype=release --wrap-mode=nodownload -Ddefault_library=shared \
	-Db_lundef=true $(MESON_ARGS)
BUILD_CMD = env $(MAKE_ENV) $(LOCALBASE)/bin/ninja -C '$(MESON_BUILD_DIR)' -j $(MAKE_JOBS)
STAGE_CMD = env DESTDIR='$(STAGEDIR)' $(LOCALBASE)/bin/meson install -C '$(MESON_BUILD_DIR)' --no-rebuild
ifdef ZPORTS_CROSS
# No meson cross file is written yet: a cross build of a meson port stops
# at the configure with a message.
CONFIGURE_CMD = echo "$(PKGORIGIN): USES=meson is not cross-built yet" >&2; exit 1
endif
