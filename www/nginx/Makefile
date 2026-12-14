# zedBSD-ports: www/nginx
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# nginx, the HTTP and reverse-proxy server (PREFIX/sbin/nginx).
#
# zedBSD has no kqueue or epoll: the event module is poll (select is built
# too, as the fallback).  nginx's configure is its own script (not
# autoconf's) and runs the programs it compiles to test the system, so the
# port is built on zedBSD itself.  Everything it writes at run time (logs,
# pid file, temporary files) is under PREFIX/var, so that a package holds
# the directories; the configuration is PREFIX/etc/nginx.

PORTNAME = nginx
DISTVERSION = 1.30.9
COMMENT = HTTP and reverse proxy server
WWW = https://nginx.org/
LICENSE = BSD-2-Clause
LICENSE_FILE = LICENSE

MASTER_SITES = https://nginx.org/download/

CROSS_BUILD = no
LIB_DEPENDS = lib/libz.so:archivers/zlib lib/libssl.so:security/openssl \
	lib/libpcre2-8.so:devel/pcre2

CONFIGURE_SCRIPT = configure
CONFIGURE_CMD = cd '$(WRKSRC)' && env $(ZPORTS_ENV) ./configure \
	--prefix='$(PREFIX)/share/nginx' --sbin-path='$(PREFIX)/sbin/nginx' \
	--conf-path='$(PREFIX)/etc/nginx/nginx.conf' \
	--error-log-path='$(PREFIX)/var/log/nginx/error.log' \
	--http-log-path='$(PREFIX)/var/log/nginx/access.log' \
	--pid-path='$(PREFIX)/var/run/nginx.pid' \
	--lock-path='$(PREFIX)/var/run/nginx.lock' \
	--http-client-body-temp-path='$(PREFIX)/var/tmp/nginx/client_body' \
	--http-proxy-temp-path='$(PREFIX)/var/tmp/nginx/proxy' \
	--http-fastcgi-temp-path='$(PREFIX)/var/tmp/nginx/fastcgi' \
	--http-uwsgi-temp-path='$(PREFIX)/var/tmp/nginx/uwsgi' \
	--http-scgi-temp-path='$(PREFIX)/var/tmp/nginx/scgi' \
	--with-cc='$(CC)' --with-cc-opt='$(CFLAGS) $(ZPORTS_CPPFLAGS)' \
	--with-ld-opt='$(ZPORTS_LDFLAGS)' \
	--with-poll_module --with-select_module --with-http_ssl_module \
	--with-http_gzip_static_module --with-http_stub_status_module \
	--with-http_realip_module

# The directories nginx writes to at run time (see the header).
POST_STAGE_CMD = mkdir -p '$(STAGEDIR)$(PREFIX)/var/log/nginx' \
	'$(STAGEDIR)$(PREFIX)/var/run' '$(STAGEDIR)$(PREFIX)/var/tmp/nginx'

include ../../Mk/port.mk
