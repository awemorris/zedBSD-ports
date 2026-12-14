# zedBSD-ports: devel/apr-util
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# APR-util (libaprutil-1): the URI, MD5, base64, bucket brigade and XML
# helpers on top of APR.  XML is expat; the database and LDAP drivers are
# left off.

PORTNAME = apr-util
DISTVERSION = 1.6.6
COMMENT = Apache Portable Runtime utility library
WWW = https://apr.apache.org/
LICENSE = Apache-2.0
LICENSE_FILE = LICENSE

MASTER_SITES = https://dlcdn.apache.org/apr/ https://archive.apache.org/dist/apr/

LIB_DEPENDS = lib/libapr-1.so:devel/apr lib/libexpat.so:textproc/expat
USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --with-apr='$(LOCALBASE)' --with-expat='$(LOCALBASE)' \
	--without-crypto --without-openssl --without-sqlite3 --without-sqlite2 \
	--without-pgsql --without-mysql --without-berkeley-db --without-gdbm \
	--without-ldap --without-odbc --without-oracle --without-freetds \
	--without-iconv --disable-static

STAGE_REMOVE = lib/*.la

include ../../Mk/port.mk
