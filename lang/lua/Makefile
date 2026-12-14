# zedBSD-ports: lang/lua
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Lua, the embeddable scripting language: PREFIX/bin/lua and luac, and
# liblua.a with its headers.  Upstream's own Makefile (no configure); the
# POSIX target, with dlopen for the C modules and no readline.

PORTNAME = lua
DISTVERSION = 5.5.1
COMMENT = Lightweight embeddable scripting language
WWW = https://www.lua.org/
LICENSE = MIT
LICENSE_FILE = doc/readme.html

MASTER_SITES = https://www.lua.org/ftp/

LUA_FLAGS = CC='$(CC)' AR='$(AR) rcu' RANLIB='$(if $(RANLIB),$(RANLIB),:)' \
	MYCFLAGS='$(CFLAGS) $(ZPORTS_CPPFLAGS)' MYLDFLAGS='$(ZPORTS_LDFLAGS)' \
	SYSCFLAGS='-DLUA_USE_POSIX -DLUA_USE_DLOPEN' SYSLIBS='-Wl,-E' \
	INSTALL_TOP='$(STAGEDIR)$(PREFIX)'
BUILD_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) -j$(MAKE_JOBS) $(LUA_FLAGS) posix
STAGE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_CMD) $(LUA_FLAGS) install

STAGE_REMOVE = share/man

include ../../Mk/port.mk
