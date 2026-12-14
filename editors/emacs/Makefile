# zedBSD-ports: editors/emacs
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# GNU Emacs, the terminal-only build (no X, no GUI toolkit, no image or
# network libraries): PREFIX/bin/emacs, PREFIX/share/emacs (the Lisp files and
# data) and PREFIX/libexec/emacs (hexl and movemail).  The program links the
# base system's libc and libutil; the curses library is linked statically.
#
# The build has no pdumper image (--with-dumping=none): emacs loads its Lisp
# files at every start.
#
# The Lisp files are byte-compiled by an emacs that runs during the build.  A
# cross build cannot run the one it makes, so it first builds an emacs for the
# host from the same source (files/build.sh) and gives it to the target's
# build as EMACS, together with the host's make-docfile and make-fingerprint.
# A native build uses its own.  The host needs a C compiler and a terminfo
# library (such as libncurses-dev).
#
# The binary before it is stripped is kept in WRKDIR/emacs.unstripped (it is
# not in the stage or the package).

PORTNAME = emacs
DISTVERSION = 30.2
PORTREVISION = 2
COMMENT = GNU Emacs editor (terminal only)
WWW = https://www.gnu.org/software/emacs/
LICENSE = GPL-3.0-or-later
LICENSE_FILE = COPYING

MASTER_SITES = https://ftp.gnu.org/gnu/emacs/ https://ftpmirror.gnu.org/gnu/emacs/
DISTFILES = emacs-$(DISTVERSION).tar.xz

USES = configure gmake
GNU_CONFIGURE = yes

# The curses library of the base system: in a cross build it is in the zedBSD
# tree's lib directory (beside the sysroot), not in the sysroot.
# (ZPORTS_CROSS and the sysroot are known only after Mk/port.mk is read, so
# these are expanded later.)
EMACS_LIBDIR = $(if $(ZPORTS_CROSS),$(patsubst %/sysroot,%/lib,$(ZEDBSD_CROSS_SYSROOT)),/usr/lib)
LDFLAGS = -L$(EMACS_LIBDIR)
# Emacs's own default (-g3 -O2): the debug information is in the unstripped
# copy only.
CFLAGS = -g3 -O2

EMACS_OPTIONS = --without-all --without-x --with-x-toolkit=no --without-gnutls \
	--without-xml2 --without-zlib --without-sqlite3 --without-lcms2 \
	--without-webp --without-modules --without-native-compilation \
	--without-compress-install
# What the zedBSD C library has, which a cross build cannot find by running
# a test.
EMACS_CACHE = ac_cv_func_malloc_0_nonnull=yes \
	ac_cv_func_realloc_0_nonnull=yes \
	ac_cv_func_calloc_0_nonnull=yes \
	gl_cv_func_working_mktime=yes \
	gl_cv_func_working_strerror=yes \
	gl_cv_func_strerror_0_works=yes \
	gl_cv_func_working_utimes=yes \
	gl_cv_func_fstatat_zero_flag=yes \
	gl_cv_func_gettimeofday_clobber=no \
	gl_cv_func_tzset_clobber=no
CONFIGURE_ARGS = $(EMACS_OPTIONS) --with-dumping=none $(EMACS_CACHE)

# Only the editor is shipped: not the helper programs of lib-src that need no
# editor (etags, ctags, ebrowse, emacsclient), the module header, the desktop
# files, the info and manual pages or the systemd unit.
STAGE_REMOVE = bin/ctags bin/ebrowse bin/etags bin/emacsclient include lib \
	share/applications share/icons share/info share/man share/metainfo

# libc and libutil are in the base system; a cross build does not look at the
# host's directories.
BASE_DEPENDS = $(if $(ZPORTS_CROSS),,/lib/libc.so /lib/libutil.so)

# A native build runs the upstream make with the compiler and the paths of the
# framework (the cc of LOCALBASE, not the base system's minimal one); a cross
# build gets its environment from the cross files.
EMACS_NATIVE_ENV = $(if $(ZPORTS_CROSS),,env $(ZPORTS_ENV) )

BUILD_CMD = $(EMACS_NATIVE_ENV)sh '$(FILESDIR)/build.sh' '$(if $(ZPORTS_CROSS),cross,native)' \
	'$(WRKSRC)' '$(WRKDIR)/host-build' '$(MAKE_CMD)' '$(MAKE_JOBS)' \
	'$(EMACS_LIBDIR)' '$(CC_FOR_BUILD)'
STAGE_CMD = $(EMACS_NATIVE_ENV)sh '$(FILESDIR)/stage.sh' '$(if $(ZPORTS_CROSS),cross,native)' \
	'$(WRKSRC)' '$(WRKDIR)/host-build' '$(MAKE_CMD)' '$(STAGEDIR)' '$(PREFIX)' \
	'$(DISTVERSION)' '$(or $(STRIP),strip)' '$(WRKDIR)/emacs.unstripped' '$(EMACS_LIBDIR)'

include ../../Mk/port.mk
