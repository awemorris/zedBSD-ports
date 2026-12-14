# zedBSD-ports: www/apache24
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# The Apache HTTP server (PREFIX/sbin/httpd, apachectl, ab).  It is built with
# the worker MPM (threads in several processes), which waits with poll(2)
# through APR since zedBSD has no epoll or kqueue.  The modules are built
# in (static), which keeps the loader out of it and is the smaller test.

PORTNAME = apache24
DISTVERSION = 2.4.72
COMMENT = Apache HTTP server
WWW = https://httpd.apache.org/
LICENSE = Apache-2.0
LICENSE_FILE = LICENSE

MASTER_SITES = https://dlcdn.apache.org/httpd/ https://archive.apache.org/dist/httpd/
DISTFILES = httpd-$(DISTVERSION).tar.gz
WRKSRC = $(WRKDIR)/httpd-$(DISTVERSION)

LIB_DEPENDS = lib/libapr-1.so:devel/apr lib/libaprutil-1.so:devel/apr-util \
	lib/libpcre2-8.so:devel/pcre2 lib/libssl.so:security/openssl \
	lib/libz.so:archivers/zlib lib/libexpat.so:textproc/expat
USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --sbindir='$(PREFIX)/sbin' --datadir='$(PREFIX)/share/apache24' \
	--includedir='$(PREFIX)/include/apache24' --libexecdir='$(PREFIX)/libexec/apache24' \
	--mandir='$(PREFIX)/share/man' --sysconfdir='$(PREFIX)/etc/apache24' \
	--localstatedir='$(PREFIX)/var/apache24' \
	--with-apr='$(LOCALBASE)' --with-apr-util='$(LOCALBASE)' \
	--with-pcre='$(LOCALBASE)/bin/pcre2-config' --with-z='$(LOCALBASE)' \
	--with-ssl='$(LOCALBASE)' --enable-ssl --with-mpm=worker \
	--enable-mods-static=most --disable-static

STAGE_REMOVE = lib/*.la share/apache24/manual

POST_STAGE_CMD = mkdir -p '$(STAGEDIR)$(PREFIX)/var/apache24/logs' \
	'$(STAGEDIR)$(PREFIX)/var/apache24/run'

include ../../Mk/port.mk
