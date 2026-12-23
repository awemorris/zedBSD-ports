# zedBSD-ports: devel/meson
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Meson, the build system whose input is meson.build and whose output is the
# Ninja files (PREFIX/bin/meson).  It is plain Python: the package
# mesonbuild goes to the site-packages of the Python port and bin/meson is a
# small script that starts it.  No setuptools or pip is needed (the Python
# port is made without ensurepip), so files/stage.sh copies the files itself.
# The compiled .pyc files are made at stage time, so they belong to the
# package and an uninstall leaves no __pycache__ behind.
#
# This is a build tool; USES=meson of other ports calls it.  It runs on the
# build machine, so the port is not cross-built: a cross build of a port
# that uses Meson takes the host's meson (see Mk/uses/meson.mk).
#
# The patch teaches Meson the C compiler and the ar of the base system, which
# are neither GNU's nor LLVM's.

PORTNAME = meson
DISTVERSION = 1.12.1
PORTREVISION = 1
COMMENT = Build system that writes Ninja files
WWW = https://mesonbuild.com/
LICENSE = Apache-2.0
LICENSE_FILE = COPYING

MASTER_SITES = https://github.com/mesonbuild/meson/releases/download/$(DISTVERSION)/

CROSS_BUILD = no

RUN_DEPENDS = bin/python3:lang/python3 bin/ninja:devel/ninja

BUILD_CMD = @:
STAGE_CMD = sh '$(FILESDIR)/stage.sh' '$(WRKSRC)' '$(STAGEDIR)$(PREFIX)' \
	'$(PREFIX)' python3.14

include ../../Mk/port.mk
