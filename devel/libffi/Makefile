# zedBSD-ports: devel/libffi
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libffi, the foreign function interface: a program calls a function whose
# arguments it learns only at run time, and makes closures that other code
# calls as ordinary functions.  GLib's GObject calls signal handlers through
# it, and Python's ctypes uses it.
#
# Mk/scripts/autotools.sh teaches the tree's config.sub and libtool the name
# zedBSD, so the upstream configure needs no patch.

PORTNAME = libffi
DISTVERSION = 3.8.3
COMMENT = Foreign function interface library
WWW = https://sourceware.org/libffi/
LICENSE = MIT
LICENSE_FILE = LICENSE

MASTER_SITES = https://github.com/libffi/libffi/releases/download/v$(DISTVERSION)/

USES = configure gmake
GNU_CONFIGURE = yes
# --disable-symvers: the loader does not read symbol versions.
# --disable-docs: the manual needs makeinfo.
# --disable-multi-os-directory: the library goes to PREFIX/lib, not ../lib64.
# --disable-exec-static-tramp: static trampolines are a Linux mechanism;
#   closures use the ordinary allocation.
CONFIGURE_ARGS = --disable-symvers --disable-docs --disable-multi-os-directory \
	--disable-exec-static-tramp

# libtool cannot check what a library of the target links to when it is
# not run on the target.
CONFIGURE_ENV = lt_cv_deplibs_check_method=pass_all

# libtool's archives describe a static link, which the ports do not make.
STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
