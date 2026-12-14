# zedBSD-ports: lang/ruby
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Ruby (PREFIX/bin/ruby, gem, irb, bundle ...), built as a shared library
# (libruby) with the default gems and the openssl, zlib and fiddle (libffi)
# extensions.  The built-in documentation (ri data, rdoc) is not installed.
#
# The build runs the miniruby it has just made, so it is made on zedBSD
# itself, not cross built.

PORTNAME = ruby
DISTVERSION = 4.0.10
COMMENT = Ruby programming language
WWW = https://www.ruby-lang.org/
LICENSE = Ruby OR BSD-2-Clause
LICENSE_FILE = COPYING

MASTER_SITES = https://cache.ruby-lang.org/pub/ruby/4.0/
DISTFILES = ruby-$(DISTVERSION).tar.xz

CROSS_BUILD = no

USES = configure gmake
GNU_CONFIGURE = yes
LIB_DEPENDS = lib/libssl.so:security/openssl lib/libz.so:archivers/zlib \
	lib/libffi.so:devel/libffi
CONFIGURE_ARGS = --enable-shared --disable-install-doc --disable-install-rdoc \
	--without-gmp --with-openssl-dir='$(LOCALBASE)' --with-opt-dir='$(LOCALBASE)'

# The json extension's SIMD code asks the CPU with __builtin_cpu_supports(),
# and the compiler runtime of zedBSD has no __cpu_model for it: the extension
# would not link.  It is built without SIMD.
MAKE_ENV = JSON_DISABLE_SIMD=1

STAGE_REMOVE = share/man share/ri

include ../../Mk/port.mk
