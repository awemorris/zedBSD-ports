# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=gmake: the upstream Makefiles need GNU make, which is a port
# (devel/gmake) and not part of the base system.  In a cross build it is the
# host's GNU make (Mk/scripts/hosttool.sh), and devel/gmake is not built.
ifdef ZPORTS_CROSS
MAKE_CMD := $(or $(shell sh '$(PORTSDIR)/Mk/scripts/hosttool.sh' gmake 2>/dev/null),gmake)
else
MAKE_CMD := $(LOCALBASE)/bin/gmake
endif
BUILD_DEPENDS += $(LOCALBASE)/bin/gmake:devel/gmake
