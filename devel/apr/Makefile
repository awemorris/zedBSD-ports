# zedBSD-ports: devel/apr
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The Apache Portable Runtime (libapr-1), which the Apache HTTP server and
# Subversion stand on.  zedBSD has no epoll or kqueue: its poll set is made
# with poll(2).  Mk/scripts/autotools.sh teaches the tree's libtool the name
# zedBSD.

PORTNAME = apr
DISTVERSION = 1.7.6
COMMENT = Apache Portable Runtime
WWW = https://apr.apache.org/
LICENSE = Apache-2.0
LICENSE_FILE = LICENSE

MASTER_SITES = https://dlcdn.apache.org/apr/ https://archive.apache.org/dist/apr/

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --enable-threads --disable-static

# build-1/libtool stays: apr-util and httpd use apr's libtool.
STAGE_REMOVE = lib/*.la share/man

include ../../Mk/port.mk
