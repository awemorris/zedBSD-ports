# zedBSD-ports: devel/gmake
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU make, installed as gmake.  The framework and the base system use the
# base make (make(1)); a port whose upstream Makefiles need GNU make says
# USES=gmake, which puts this port in its BUILD_DEPENDS (Mk/uses/gmake.mk).
#
# GNU make is built with its own build.sh, which needs no make: the base
# make is not asked to read GNU make's Makefile.  That first make, copied
# to make-boot, then runs GNU make's Makefile (which builds make again,
# with its dependency records) and the install into the stage: the make
# that runs is never the file the link is writing.

PORTNAME = gmake
DISTVERSION = 4.4.1
DISTFILES = make-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/make-$(DISTVERSION)
COMMENT = GNU version of make
WWW = https://www.gnu.org/software/make/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/make/ \
	https://ftpmirror.gnu.org/make/

# build.sh makes a make that then runs the rest of the build: that program is
# made for zedBSD and cannot run on another system.
CROSS_BUILD = no

USES = configure
GNU_CONFIGURE = yes
# Installed as gmake (and gmake.1), beside the base make; no Guile.
CONFIGURE_ARGS = --program-prefix=g --without-guile

BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) sh ./build.sh && \
	cp make make-boot && rm -f make && \
	env $(ZPORTS_ENV) ./make-boot -j$(MAKE_JOBS)
STAGE_CMD = cd '$(WRKSRC)' && ./make-boot install DESTDIR='$(STAGEDIR)'

# The info manual's directory file, which a later install would overwrite.
STAGE_REMOVE = share/info/dir

include ../../Mk/port.mk
