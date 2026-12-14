# zedBSD-ports: devel/libevent
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# libevent, the event notification library.  OpenSSL support is off; the
# regression tests and the samples are not built.

PORTNAME = libevent
DISTVERSION = 2.1.13
COMMENT = Event notification library
WWW = https://libevent.org/
LICENSE = BSD-3-Clause
LICENSE_FILE = LICENSE

MASTER_SITES = https://github.com/libevent/libevent/releases/download/release-$(DISTVERSION)-stable/
DISTFILES = libevent-$(DISTVERSION)-stable.tar.gz
WRKSRC = $(WRKDIR)/libevent-$(DISTVERSION)-stable

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-openssl --disable-samples --disable-libevent-regress \
	--disable-static

STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
