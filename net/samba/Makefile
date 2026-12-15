# zedBSD-ports: net/samba
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Samba as a file server and client: smbd, nmbd, smbclient, smbpasswd,
# testparm, pdbedit and the other tools of source3, with the bundled talloc,
# tdb, tevent, ldb and Heimdal libraries in PREFIX/lib/private.  It is not an
# Active Directory domain controller and has no AD membership, LDAP, winbind,
# PAM, ACLs, quotas, printing, Python modules or JSON audit log.
#
# The build is waf (Python), run by the upstream configure and Makefile, and
# it runs the tools it has just made (asn1_compile, compile_et), so it is made
# on zedBSD itself, not cross built.

PORTNAME = samba
DISTVERSION = 4.25.3
COMMENT = SMB/CIFS file server and client
WWW = https://www.samba.org/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://download.samba.org/pub/samba/stable/

CROSS_BUILD = no

USES = configure gmake
BUILD_DEPENDS = $(LOCALBASE)/bin/python3:lang/python3 \
	$(LOCALBASE)/lib/perl5/site_perl/5.42.3/Parse/Yapp/Driver.pm:devel/p5-Parse-Yapp \
	$(LOCALBASE)/bin/perl:lang/perl5 \
	$(LOCALBASE)/bin/bison:devel/bison $(LOCALBASE)/bin/flex:devel/flex \
	$(LOCALBASE)/bin/pkgconf:devel/pkgconf
LIB_DEPENDS = lib/libgnutls.so:security/gnutls lib/libz.so:archivers/zlib
CONFIGURE_ENV = PYTHON='$(LOCALBASE)/bin/python3'
CONFIGURE_ARGS = --enable-fhs --sysconfdir='$(PREFIX)/etc' --localstatedir=/var \
	--with-privatedir='$(PREFIX)/etc/samba/private' \
	--with-lockdir=/var/db/samba --with-statedir=/var/db/samba \
	--with-cachedir=/var/db/samba --with-piddir=/var/run/samba \
	--with-logfilebase=/var/log/samba \
	--disable-python --without-ad-dc --without-json --without-ads \
	--without-ldap --without-ldb-lmdb --without-winbind --without-pam \
	--without-acl-support --without-quotas --without-systemd \
	--without-regedit --without-libarchive --without-gpgme --without-dmapi \
	--without-fam --without-libunwind --without-lttng --without-gettext \
	--without-utmp --disable-cups --disable-iprint --disable-avahi \
	--disable-glusterfs --disable-cephfs --disable-spotlight
MAKE_ENV = PYTHON='$(LOCALBASE)/bin/python3' JOBS=$(MAKE_JOBS)

STAGE_REMOVE = share/man

include ../../Mk/port.mk
