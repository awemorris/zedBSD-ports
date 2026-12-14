# zedBSD-ports: net/iperf3
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# iperf3, the network throughput tester (PREFIX/bin/iperf3, libiperf).

PORTNAME = iperf3
DISTVERSION = 3.22.1
COMMENT = Network throughput tester
WWW = https://software.es.net/iperf/
LICENSE = BSD-3-Clause
LICENSE_FILE = LICENSE

MASTER_SITES = https://downloads.es.net/pub/iperf/
DISTFILES = iperf-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/iperf-$(DISTVERSION)

LIB_DEPENDS = lib/libssl.so:security/openssl
USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --with-openssl='$(LOCALBASE)' --disable-static

STAGE_REMOVE = lib/*.la share/man

include ../../Mk/port.mk
