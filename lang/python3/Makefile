# zedBSD-ports: lang/python3
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# CPython: PREFIX/bin/python3.14 (and python3), the shared library
# libpython3.14 and the standard library in PREFIX/lib/python3.14 with its
# extension modules.  The default build (with the GIL) is made as a shared
# library, without the bootstrap of pip (ensurepip) and without mimalloc (its
# Unix layer uses system calls the base system does not offer; the allocator
# is pymalloc over the C library's malloc).
#
# The standard library is installed without the test suite, tkinter, IDLE,
# turtledemo, ensurepip, the configuration directory of the static library
# (config-3.14), the test-only extension modules (_test*, xx*) and the
# optimized bytecode (.opt-1, .opt-2).
#
# A native build teaches the tree's config.guess the name zedBSD first
# (Mk/scripts/autotools.sh).  A cross build needs a Python of the same
# version for the build machine (--with-build-python); files/hostpython.sh
# makes one from the same source before the configure step.
#
# The packet sockets of the base system are addressed by struct sockaddr_l2,
# not by the struct sockaddr_ll that the socket module writes its AF_PACKET
# support against, so configure is told that <netpacket/packet.h> is absent.

PORTNAME = python3
DISTVERSION = 3.14.8
PORTREVISION = 0
COMMENT = Python 3 interpreter
WWW = https://www.python.org/
LICENSE = PSF-2.0
LICENSE_FILE = LICENSE

MASTER_SITES = https://www.python.org/ftp/python/$(DISTVERSION)/
DISTFILES = Python-$(DISTVERSION).tar.xz
WRKSRC = $(WRKDIR)/Python-$(DISTVERSION)

USES = configure gmake

PYTHON3_SHORT = 3.14
PYTHON3_HOSTDIR = $(WRKDIR)/host

# What configure cannot find out in a cross build: getaddrinfo works, IPv6
# included; /dev/ptmx is there and the old BSD /dev/ptc is not; the words of a
# double are in the order of the little endian CPUs (it looks for strings in
# an object file, which the native compiler's output does not give it).
PYTHON3_CACHE = ac_cv_buggy_getaddrinfo=no \
	ac_cv_file__dev_ptmx=yes \
	ac_cv_file__dev_ptc=no \
	ac_cv_header_netpacket_packet_h=no \
	ax_cv_c_float_words_bigendian=no

# The Python of the build machine is made before configure runs.  (ZPORTS_CROSS
# is known only after Mk/port.mk is read, so these are expanded later.)
CONFIGURE_FIXUP = $(if $(ZPORTS_CROSS),sh '$(FILESDIR)/hostpython.sh' \
	'$(WRKSRC)' '$(PYTHON3_HOSTDIR)' '$(MAKE_CMD)' '$(MAKE_JOBS)' \
	'$(CC_FOR_BUILD)' &&,sh '$(SCRIPTSDIR)/autotools.sh' '$(WRKSRC)' &&)
CONFIGURE_ENV = $(if $(ZPORTS_CROSS),CONFIG_SITE='$(ZEDBSD_CROSS_AUTOCONF_CACHE)')
CONFIGURE_ARGS = --enable-shared --without-ensurepip --without-mimalloc \
	$(PYTHON3_CACHE) \
	$(if $(ZPORTS_CROSS),--host='$(ZEDBSD_CROSS_TRIPLE)' \
	--build="$$(sh '$(SCRIPTSDIR)/buildtriple.sh' '$(WRKSRC)' '$(CC_FOR_BUILD)')" \
	--with-build-python='$(PYTHON3_HOSTDIR)/install/bin/python$(PYTHON3_SHORT)')

LIB_DEPENDS = lib/libffi.so:devel/libffi

STAGE_REMOVE = lib/python$(PYTHON3_SHORT)/test \
	lib/python$(PYTHON3_SHORT)/idlelib \
	lib/python$(PYTHON3_SHORT)/tkinter \
	lib/python$(PYTHON3_SHORT)/turtledemo \
	lib/python$(PYTHON3_SHORT)/ensurepip \
	lib/python$(PYTHON3_SHORT)/config-$(PYTHON3_SHORT)* \
	lib/python$(PYTHON3_SHORT)/lib-dynload/_test* \
	lib/python$(PYTHON3_SHORT)/lib-dynload/xx* \
	bin/idle3* bin/pydoc3* share/man \
	include lib/pkgconfig

# The optimized bytecode is in __pycache__ directories at every depth.
POST_STAGE_CMD = find '$(STAGEDIR)$(PREFIX)/lib/python$(PYTHON3_SHORT)' \
	\( -name '*.opt-1.pyc' -o -name '*.opt-2.pyc' \) -exec rm -f {} +

include ../../Mk/port.mk
