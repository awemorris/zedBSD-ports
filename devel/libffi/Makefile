# zedBSD-ports: devel/libffi
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libffi, for Python's ctypes and GLib's GObject.  The zedBSD tree's
# userland/other/libffi patched config.sub and libtool for the name
# zedBSD; here Mk/scripts/autotools.sh does that for every autoconf port.

PORTNAME = libffi
DISTVERSION = 3.8.3
COMMENT = Foreign function interface library
WWW = https://sourceware.org/libffi/
LICENSE = MIT
LICENSE_FILE = LICENSE

MASTER_SITES = https://github.com/libffi/libffi/releases/download/v$(DISTVERSION)/

USES = configure gmake
GNU_CONFIGURE = yes
# The libraries go to PREFIX/lib, whatever the compiler's multilib name.
CONFIGURE_ARGS = --disable-docs --disable-multi-os-directory

STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
