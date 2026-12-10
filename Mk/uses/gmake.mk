# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=gmake: the upstream Makefiles need GNU make, which is a port
# (devel/gmake) and not part of the base system.
MAKE_CMD := $(LOCALBASE)/bin/gmake
BUILD_DEPENDS += $(LOCALBASE)/bin/gmake:devel/gmake
