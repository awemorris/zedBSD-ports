# zedBSD-ports: devel/electric-fence
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Electric Fence, a malloc debugger: every allocation gets its own pages with
# an inaccessible guard page next to it, so an overrun, an underrun or a use
# after free faults at once.  Link a program with -lefence, or run it with
# LD_PRELOAD=PREFIX/lib/libefence.so.0.
#
# It rests on mmap, mprotect and munmap, which makes its confidence tests
# (eftest, tstheap) a test of the system's memory protection: they are built
# here (not run, so a cross build works) and the tarball's `make` runs them.
# The source is Debian's (the original upstream has been gone for years).

PORTNAME = electric-fence
DISTVERSION = 2.2.5
COMMENT = Malloc debugger that puts a guard page at every allocation
WWW = https://packages.debian.org/source/sid/electric-fence
LICENSE = GPL-2.0-only
LICENSE_FILE = COPYING

MASTER_SITES = http://deb.debian.org/debian/pool/main/e/electric-fence/
DISTFILES = electric-fence_$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/electric-fence

# The Makefile's own flags, with the ports' include path added; the tests
# are linked the same way.
EFENCE_CFLAGS = -O2 -fno-builtin-malloc -g -Wall -DUSE_SEMAPHORE -fPIC \
	$(ZPORTS_CPPFLAGS)
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) CC='$(CC)' AR='$(AR)' \
	CFLAGS='$(EFENCE_CFLAGS)' libefence.a libefence.so.0.0 tstheap eftest
STAGE_CMD = cd '$(WRKSRC)' && d='$(STAGEDIR)$(PREFIX)' && \
	mkdir -p "$$d/lib" "$$d/share/man/man3" "$$d/share/licenses/$(PORTNAME)" \
		"$$d/libexec/$(PORTNAME)" && \
	install -m 644 libefence.a "$$d/lib/" && \
	install -m 755 libefence.so.0.0 "$$d/lib/" && \
	ln -sf libefence.so.0.0 "$$d/lib/libefence.so.0" && \
	ln -sf libefence.so.0.0 "$$d/lib/libefence.so" && \
	install -m 644 libefence.3 "$$d/share/man/man3/" && \
	install -m 644 COPYING "$$d/share/licenses/$(PORTNAME)/" && \
	install -m 755 eftest tstheap "$$d/libexec/$(PORTNAME)/"

include ../../Mk/port.mk
