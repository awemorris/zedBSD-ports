# zedBSD-ports: databases/postgresql
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# PostgreSQL, the database server and its client programs (psql, pg_dump,
# initdb, pg_ctl and the rest), with the client library libpq.  It is a heavy
# test of the system: processes sharing memory, semaphores, fsync, many files.
# The optional parts are left off: readline (the terminal library of zedBSD is
# not in the ports yet), ICU, LLVM JIT, the languages (Perl, Python, Tcl),
# LDAP, PAM, Kerberos.

PORTNAME = postgresql
DISTVERSION = 18.7
COMMENT = PostgreSQL database server and client programs
WWW = https://www.postgresql.org/
LICENSE = PostgreSQL
LICENSE_FILE = COPYRIGHT

MASTER_SITES = https://ftp.postgresql.org/pub/source/v$(DISTVERSION)/
DISTFILES = postgresql-$(DISTVERSION).tar.bz2
WRKSRC = $(WRKDIR)/postgresql-$(DISTVERSION)

BUILD_DEPENDS = $(LOCALBASE)/bin/bison:devel/bison $(LOCALBASE)/bin/flex:devel/flex
LIB_DEPENDS = lib/libz.so:archivers/zlib lib/libssl.so:security/openssl
USES = configure gmake
GNU_CONFIGURE = yes
CONFIGURE_ARGS = --without-readline --without-icu --without-llvm --with-ssl=openssl \
	--with-zlib --without-perl --without-python --without-tcl --without-pam \
	--without-ldap --without-gssapi --without-libxml --without-libxslt \
	--without-lz4 --without-zstd --disable-nls \
	--with-includes='$(LOCALBASE)/include' --with-libraries='$(LOCALBASE)/lib'

# The server's data directory is made by initdb, not by the package.
STAGE_REMOVE = share/doc

include ../../Mk/port.mk
