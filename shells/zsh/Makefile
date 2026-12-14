# zedBSD-ports: shells/zsh
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The Z shell.  The dynamic modules and the pcre module are off.

PORTNAME = zsh
DISTVERSION = 5.9.2
COMMENT = Z shell
WWW = https://www.zsh.org/
LICENSE = Zsh
LICENSE_FILE = LICENCE

MASTER_SITES = https://www.zsh.org/pub/
DISTFILES = zsh-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --disable-pcre --without-tcsetpgrp --enable-multibyte zsh_cv_sys_fifo=yes \
	ac_cv_func_setupterm=no

STAGE_REMOVE = share/man share/info

include ../../Mk/port.mk
