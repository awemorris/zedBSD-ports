# zedBSD-ports: security/openssh
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# OpenSSH, the portable release: ssh, scp, sftp, ssh-keygen, ssh-agent and
# the server (sshd).  The base system has its own ssh; this one installs
# under PREFIX (/usr/local), with its configuration in PREFIX/etc/ssh, and
# is built against the OpenSSL port.  No host keys are made at install time
# (install-nokeys): ssh-keygen -A makes them.
#
# /var/empty, where the unprivileged half of sshd changes its root to, is
# made by the installing user (the same directory the base system's sshd
# uses).

PORTNAME = openssh
DISTVERSION = 10.5p1
COMMENT = OpenSSH secure shell client and server (portable)
WWW = https://www.openssh.com/
LICENSE = BSD-2-Clause AND BSD-3-Clause AND ISC AND MIT
LICENSE_FILE = LICENCE

MASTER_SITES = https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/

GNU_CONFIGURE = yes
USES = configure gmake
LIB_DEPENDS = lib/libssl.so:security/openssl
# --without-zlib: the protocol works without compression.  --without-pam:
# there is no PAM.  --disable-strip: the package's files are the built ones.
CONFIGURE_ARGS = --sysconfdir='$(PREFIX)/etc/ssh' --with-ssl-dir='$(LOCALBASE)' \
	--with-privsep-path=/var/empty --with-privsep-user=sshd \
	--without-zlib --without-pam --disable-strip
INSTALL_TARGET = install-nokeys

STAGE_REMOVE = share/man

include ../../Mk/port.mk
