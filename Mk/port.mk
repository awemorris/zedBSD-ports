# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

#
# The rules every port shares.  A port's Makefile sets its variables and
# ends with
#
#	include ../../Mk/port.mk
#
# Written for the make of the base system (make(1)): POSIX rules, ifeq,
# ifdef, define and the functions make(1) lists; nothing else.
#
# The variables of a port:
#
#   PORTNAME DISTVERSION     the name and the upstream version
#   PORTREVISION             zedBSD's revision of the port (default 0);
#                            raised when its patches or Makefile change
#   COMMENT WWW              one line about it, and its home
#   LICENSE LICENSE_FILE     the SPDX expression, and the files in WRKSRC
#                            (staged in share/licenses/PORTNAME with +LICENSE)
#   MASTER_SITES             where DISTFILES are (tried in order)
#   DISTFILES                the archives (default PORTNAME-DISTVERSION.tar.gz);
#                            their size and SHA-256 are in distinfo
#   WRKSRC                   the extracted tree (default PORTNAME-DISTVERSION)
#   USES                     configure | gmake | make | cmake | meson | cxx
#                            (cxx: a C++ port; it depends on devel/libcxx, and
#                            a cross build is given its headers and libraries)
#   CONFIGURE_ARGS MAKE_ARGS INSTALL_TARGET
#   LIB_DEPENDS RUN_DEPENDS BUILD_DEPENDS EXTRACT_DEPENDS
#                            FILE:ORIGIN, the port ORIGIN (GENRE/NAME)
#                            installed when FILE (under LOCALBASE, or an
#                            absolute path) is missing.  A .tar.xz or
#                            .tar.bz2 in DISTFILES adds archivers/xz or
#                            archivers/bzip2 to EXTRACT_DEPENDS itself
#   BASE_DEPENDS             absolute paths the base system must have
#   ONLY_FOR_ARCHS NOT_FOR_ARCHS
#   STAGE_REMOVE             paths under the stage's PREFIX to drop
#                            (shell patterns, such as lib/*.a)
#   POST_STAGE_CMD           a command run after the upstream install into
#                            the stage (such as a link it does not make)
#   CROSS_BUILD              yes (default), no or only: whether the port can
#                            be built for zedBSD on another system (see
#                            "Cross building").  no is for a port whose build
#                            runs the programs it makes (perl's miniperl, a
#                            code generator): a cross build stops with
#                            "ORIGIN: not cross-buildable; build it
#                            natively".  only is for a port that cannot be
#                            built on zedBSD itself: a native build stops
#                            with "ORIGIN: cross build only".
#
# The targets: fetch checksum extract patch configure build stage install
# uninstall (deinstall) reinstall meta package upload clean distclean
# describe depends show-portname.  package makes
# PACKAGES/ARCH/PKGNAME.tar.gz from the stage: +META (the description:
# name, version, origin, arch, abi, prefix, comment, www, license, depends,
# flatsize; Mk/scripts/meta.sh) and +MANIFEST first, then the stage's
# files; it is a file, made again only when the stage is newer, and the
# same stage gives the same bytes (SOURCE_DATE_EPOCH, default the newest source
# file's time, is the time of every member).  upload puts it in the release bucket (Mk/scripts/upload.sh,
# which says what it reads from the environment).  ABI (default
# zedbsd:MAJOR of uname -r) is what a package says it was built for.
# install writes the record /var/pkg/db/NAME (PKG_DBDIR: +META +MANIFEST
# +DIRS +SOURCE +DEPENDS), the same the package tool writes; the older
# /var/db/zports is not read or written.
# make with no target goes up to stage.  Everything up to stage
# runs as any user (the builder: make), and install and uninstall write
# DESTDIR (default the running system) and run as root there (su; make
# install).  The ports a port needs are installed as it goes, which
# writes the system too: as root, make depends installs them all first,
# and the builder's make then finds them there.
#
# Cross building (Mk/host.mk, run by the host's GNU make): with
#
#	make ZEDBSD_CROSS_ENV=<zedBSD tree>/build/<platform>/cross/environment.sh
#
# (the file the zedBSD tree writes; or ZEDBSD_CROSS_TRIPLE and the compilers
# in the environment, as that file leaves them once sourced) the port is
# built on the host for zedBSD.  Without it nothing changes.  In a cross build:
#
#   - ARCH, CC, CXX, LD, AR, RANLIB, NM, STRIP, OBJCOPY, OBJDUMP and READELF
#     come from the triple and the file; ZEDBSD_CROSS_TRIPLE,
#     ZEDBSD_CROSS_SYSROOT, ZEDBSD_CROSS_CMAKE_TOOLCHAIN and
#     ZEDBSD_CROSS_AUTOCONF_CACHE are passed to the build.
#   - The host supplies FETCH (curl), PAX (Mk/scripts/hostpax.sh over tar),
#     SHA256 (sha256sum) and GZIP.
#   - GNU_CONFIGURE adds --host=TRIPLE --build=<this machine> and reads the
#     cache as CONFIG_SITE; USES=cmake adds the toolchain file.
#   - The programs a port builds with (BUILD_DEPENDS and EXTRACT_DEPENDS
#     files in bin/ or sbin/: gmake, cmake, ninja, pkgconf, xz...) are the
#     host's, found on PATH; one that is missing stops the build, and no port
#     is built for the host.  The other dependencies are zedBSD libraries:
#     they are built and installed into CROSS_DEPENDS_ROOT (default
#     WRKDIRPREFIX/ARCH/localbase; DESTDIR of their make) and the build is
#     pointed there with -I, -L, -Wl,-rpath-link and PKG_CONFIG_LIBDIR with
#     PKG_CONFIG_SYSROOT_DIR.
#   - install and uninstall need a DESTDIR; the running system is not
#     written.  install also puts LIB_DEPENDS and RUN_DEPENDS there.
#   - CROSS_BUILD=no stops the port (above).
#

_ZPORTS_PORT_MK := $(lastword $(MAKEFILE_LIST))
PORTSDIR := $(patsubst %/,%,$(dir $(abspath $(dir $(_ZPORTS_PORT_MK)))))
ZPORTS_SETTINGS_ONLY := 1
include $(PORTSDIR)/Makefile

SCRIPTSDIR := $(PORTSDIR)/Mk/scripts

################################################
# The port
################################################

MASTERDIR := $(shell pwd)
PKGORIGIN := $(notdir $(patsubst %/,%,$(dir $(MASTERDIR))))/$(notdir $(MASTERDIR))
ARCH ?= $(shell uname -m)
CROSS_BUILD ?= yes

ifndef PORTNAME
$(error $(PKGORIGIN): PORTNAME is not set)
endif
ifndef DISTVERSION
$(error $(PKGORIGIN): DISTVERSION is not set)
endif

PORTREVISION ?= 0
PKGNAME := $(PORTNAME)-$(DISTVERSION)$(if $(filter-out 0,$(PORTREVISION)),_$(PORTREVISION))
DISTFILES ?= $(PORTNAME)-$(DISTVERSION).tar.gz
DISTINFO_FILE ?= $(MASTERDIR)/distinfo
PATCHDIR ?= $(MASTERDIR)/patches
FILESDIR ?= $(MASTERDIR)/files
PATCHES ?= $(sort $(wildcard $(PATCHDIR)/*.patch))

WRKDIR ?= $(WRKDIRPREFIX)/$(ARCH)/$(PKGORIGIN)
WRKSRC ?= $(WRKDIR)/$(PORTNAME)-$(DISTVERSION)
STAGEDIR ?= $(WRKDIR)/stage
DESTDIR ?=

LIB_DEPENDS ?=
RUN_DEPENDS ?=
BUILD_DEPENDS ?=
EXTRACT_DEPENDS ?=
ifneq ($(filter %.tar.xz %.txz,$(DISTFILES)),)
EXTRACT_DEPENDS += bin/xz:archivers/xz
endif
ifneq ($(filter %.tar.bz2 %.tbz,$(DISTFILES)),)
EXTRACT_DEPENDS += bin/bzip2:archivers/bzip2
endif
BASE_DEPENDS ?=
ONLY_FOR_ARCHS ?=
NOT_FOR_ARCHS ?=
STAGE_REMOVE ?=
POST_STAGE_CMD ?=
LICENSE ?=
LICENSE_FILE ?=
COMMENT ?=
CONFIGURE_ARGS ?=
MAKE_ARGS ?=
INSTALL_TARGET ?= install

# What a build is told of LOCALBASE: its headers, its libraries (and the
# run-time search path, so a program finds them whether or not the loader
# searches LOCALBASE/lib itself) and its pkg-config files.
CPPFLAGS ?=
CFLAGS ?= -O2
LDFLAGS ?=
CONFIGURE_ENV ?=
MAKE_ENV ?=
ifdef ZPORTS_CROSS
# A cross build finds the zedBSD libraries a port needs in CROSS_DEPENDS_ROOT
# (the install root of their ports, under LOCALBASE), not in the host's
# directories; the run-time search path is still the target's PREFIX.  The
# host's programs are found as they are on PATH.
CROSS_DEPENDS_ROOT ?= $(WRKDIRPREFIX)/$(ARCH)/localbase
ZPORTS_DEPSBASE := $(CROSS_DEPENDS_ROOT)$(LOCALBASE)
endif

# USES=cxx adds to LIB_DEPENDS, CXXFLAGS and LDFLAGS, so it is read before the
# environment of the build is made from them.
ifneq ($(filter cxx,$(USES)),)
include $(PORTSDIR)/Mk/uses/cxx.mk
endif

ifdef ZPORTS_CROSS
ZPORTS_PATH = $$PATH
ZPORTS_CPPFLAGS := -I$(ZPORTS_DEPSBASE)/include $(CPPFLAGS)
ZPORTS_LDFLAGS := -L$(ZPORTS_DEPSBASE)/lib -Wl,-rpath-link,$(ZPORTS_DEPSBASE)/lib \
	-Wl,-rpath,$(PREFIX)/lib $(LDFLAGS)
ZPORTS_ENV := CC='$(CC)' CXX='$(CXX)' LD='$(LD)' AR='$(AR)' RANLIB='$(RANLIB)' NM='$(NM)' \
	STRIP='$(STRIP)' OBJCOPY='$(OBJCOPY)' OBJDUMP='$(OBJDUMP)' READELF='$(READELF)' \
	CC_FOR_BUILD='$(CC_FOR_BUILD)' CFLAGS='$(CFLAGS)' CPPFLAGS='$(ZPORTS_CPPFLAGS)' \
	LDFLAGS='$(ZPORTS_LDFLAGS)' $(if $(ZPORTS_CXX),CXXFLAGS='$(CXXFLAGS)') PKG_CONFIG_PATH= \
	PKG_CONFIG_LIBDIR='$(ZPORTS_DEPSBASE)/lib/pkgconfig:$(ZPORTS_DEPSBASE)/share/pkgconfig' \
	PKG_CONFIG_SYSROOT_DIR='$(CROSS_DEPENDS_ROOT)' \
	ZEDBSD_CROSS_TRIPLE='$(ZEDBSD_CROSS_TRIPLE)' ZEDBSD_CROSS_SYSROOT='$(ZEDBSD_CROSS_SYSROOT)' \
	ZEDBSD_CROSS_CMAKE_TOOLCHAIN='$(ZEDBSD_CROSS_CMAKE_TOOLCHAIN)' \
	ZEDBSD_CROSS_AUTOCONF_CACHE='$(ZEDBSD_CROSS_AUTOCONF_CACHE)'
# What a dependency's own make is told (Mk/scripts/depends.sh runs it in a
# clean environment): the environment file, or else every value.
ZPORTS_CROSS_PASS := CROSS_DEPENDS_ROOT='$(CROSS_DEPENDS_ROOT)' \
	$(if $(strip $(ZEDBSD_CROSS_ENV)),ZEDBSD_CROSS_ENV='$(ZPORTS_CROSS_ENVFILE)',\
	$(foreach name,$(ZPORTS_CROSS_NAMES),$(name)='$($(name))'))
else
ZPORTS_PATH = $(LOCALBASE)/bin:$$PATH
ZPORTS_CPPFLAGS := -I$(LOCALBASE)/include $(CPPFLAGS)
ZPORTS_LDFLAGS := -L$(LOCALBASE)/lib -Wl,-rpath,$(PREFIX)/lib $(LDFLAGS)
ZPORTS_ENV := PATH="$(ZPORTS_PATH)" CC='$(CC)' CXX='$(CXX)' CFLAGS='$(CFLAGS)' CPPFLAGS='$(ZPORTS_CPPFLAGS)' \
	LDFLAGS='$(ZPORTS_LDFLAGS)' PKG_CONFIG_PATH='$(LOCALBASE)/lib/pkgconfig:$(LOCALBASE)/share/pkgconfig'
endif

# The cookies: each step is done once, until clean.
COOKIE_EXTRACT := $(WRKDIR)/.extract_done
COOKIE_PATCH := $(WRKDIR)/.patch_done
COOKIE_CONFIGURE := $(WRKDIR)/.configure_done
COOKIE_BUILD := $(WRKDIR)/.build_done
COOKIE_STAGE := $(WRKDIR)/.stage_done
STAGE_MANIFEST := $(WRKDIR)/+MANIFEST

# The method of the port's upstream build.
ifneq ($(filter configure,$(USES)),)
include $(PORTSDIR)/Mk/uses/configure.mk
endif
ifneq ($(filter gmake,$(USES)),)
include $(PORTSDIR)/Mk/uses/gmake.mk
endif
ifneq ($(filter cmake,$(USES)),)
include $(PORTSDIR)/Mk/uses/cmake.mk
endif
ifneq ($(filter meson,$(USES)),)
include $(PORTSDIR)/Mk/uses/meson.mk
endif
MAKE_CMD ?= make
CONFIGURE_SCRIPT ?=
BUILD_CMD ?= cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_ENV) $(MAKE_CMD) -j$(MAKE_JOBS) $(MAKE_ARGS)
STAGE_CMD ?= cd '$(WRKSRC)' && env $(ZPORTS_ENV) $(MAKE_ENV) $(MAKE_CMD) $(MAKE_ARGS) DESTDIR='$(STAGEDIR)' $(INSTALL_TARGET)

################################################
# The goals
################################################

.PHONY: all fetch checksum extract patch configure build stage install \
	uninstall deinstall reinstall meta package upload clean distclean describe \
	check-arch check-cross check-destdir depends depends-extract depends-build depends-lib depends-run \
	show-depends show-portname

all: stage

# Whether the port is made for this machine.
check-arch:
	@if [ -n '$(strip $(ONLY_FOR_ARCHS))' ]; then \
		case ' $(ONLY_FOR_ARCHS) ' in *' $(ARCH) '*) ;; \
		*) echo "$(PKGORIGIN): only for $(ONLY_FOR_ARCHS), not $(ARCH)" >&2; exit 1 ;; esac; \
	fi
	@case ' $(NOT_FOR_ARCHS) ' in *' $(ARCH) '*) \
		echo "$(PKGORIGIN): not for $(ARCH)" >&2; exit 1 ;; esac

# Whether the port may be built this way (CROSS_BUILD, above).
check-cross:
ifdef ZPORTS_CROSS
ifeq ($(CROSS_BUILD),no)
	@echo "$(PKGORIGIN): not cross-buildable; build it natively" >&2; exit 1
endif
else
ifeq ($(CROSS_BUILD),only)
	@echo "$(PKGORIGIN): cross build only" >&2; exit 1
endif
endif

# A cross build writes DESTDIR only, never the host.
check-destdir:
	@[ -n '$(DESTDIR)' ] || { echo "$(PKGORIGIN): a cross build installs into a DESTDIR (make DESTDIR=...), not the host" >&2; exit 1; }

fetch: check-arch check-cross
	@sh '$(SCRIPTSDIR)/distfiles.sh' fetch '$(DISTDIR)' '$(DISTINFO_FILE)' \
		'$(FETCH)' '$(SHA256)' '$(MASTER_SITE_OVERRIDE) $(MASTER_SITES)' $(DISTFILES)

checksum: fetch
	@sh '$(SCRIPTSDIR)/distfiles.sh' checksum '$(DISTDIR)' '$(DISTINFO_FILE)' \
		'$(FETCH)' '$(SHA256)' '' $(DISTFILES)

extract: $(COOKIE_EXTRACT)
$(COOKIE_EXTRACT):
	@$(MAKE) -s checksum
	@$(MAKE) -s depends-extract
	@rm -rf '$(WRKDIR)'
	@mkdir -p '$(WRKDIR)'
	@PATH="$(ZPORTS_PATH)" sh '$(SCRIPTSDIR)/extract.sh' '$(WRKDIR)' '$(DISTDIR)' '$(PAX)' '$(PORTSDIR)/Mk/bootstrap' '$(CC)' \
		'$(WRKDIRPREFIX)/$(ARCH)/.bootstrap' $(DISTFILES)
	@sh '$(SCRIPTSDIR)/epoch.sh' '$(WRKDIR)' '$(WRKSRC)'
	@touch '$@'

patch: $(COOKIE_PATCH)
$(COOKIE_PATCH): $(COOKIE_EXTRACT)
	@for p in $(PATCHES) ''; do \
		[ -n "$$p" ] || continue; \
		echo "===> Applying $${p##*/}"; \
		$(PATCH) -p1 -N -d '$(WRKSRC)' -i "$$p" || exit 1; \
	done
	@touch '$@'

# The ports this one is built against or with, installed first.
depends: depends-extract depends-build depends-lib depends-run
ifdef ZPORTS_CROSS
# Cross: the programs are the host's (-t), the libraries go to
# CROSS_DEPENDS_ROOT; what runs on zedBSD goes to DESTDIR.
depends-extract:
	@env $(ZPORTS_CROSS_PASS) sh '$(SCRIPTSDIR)/depends.sh' -t '$(PORTSDIR)' '$(LOCALBASE)' '$(CROSS_DEPENDS_ROOT)' $(EXTRACT_DEPENDS)
depends-build:
	@env $(ZPORTS_CROSS_PASS) sh '$(SCRIPTSDIR)/depends.sh' -t '$(PORTSDIR)' '$(LOCALBASE)' '$(CROSS_DEPENDS_ROOT)' $(BUILD_DEPENDS)
depends-lib:
	@env $(ZPORTS_CROSS_PASS) sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(CROSS_DEPENDS_ROOT)' $(LIB_DEPENDS)
depends-run:
	@if [ -n '$(DESTDIR)' ]; then \
		env $(ZPORTS_CROSS_PASS) sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(DESTDIR)' $(LIB_DEPENDS) $(RUN_DEPENDS); \
	else \
		echo "===> $(PKGORIGIN): LIB_DEPENDS and RUN_DEPENDS are installed with a DESTDIR"; \
	fi
else
depends-extract:
	@sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(DESTDIR)' $(EXTRACT_DEPENDS)
depends-build:
	@sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(DESTDIR)' $(BUILD_DEPENDS)
depends-lib:
	@sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(DESTDIR)' $(LIB_DEPENDS)
depends-run:
	@sh '$(SCRIPTSDIR)/depends.sh' '$(PORTSDIR)' '$(LOCALBASE)' '$(DESTDIR)' $(RUN_DEPENDS)
endif

configure: $(COOKIE_CONFIGURE)
$(COOKIE_CONFIGURE): $(COOKIE_PATCH)
	@$(MAKE) -s depends-build depends-lib
	@for f in $(BASE_DEPENDS) ''; do \
		[ -n "$$f" ] || continue; \
		test -e "$$f" || { echo "$(PKGORIGIN): the base system has no $$f" >&2; exit 1; }; \
	done
	@echo "===> Configuring $(PKGNAME)"
	$(if $(strip $(CONFIGURE_SCRIPT)),$(CONFIGURE_CMD),@:)
	@touch '$@'

build: $(COOKIE_BUILD)
$(COOKIE_BUILD): $(COOKIE_CONFIGURE)
	@echo "===> Building $(PKGNAME)"
	$(BUILD_CMD)
	@touch '$@'

# The upstream install into the stage, the paths the port drops, the
# license files and +LICENSE index, and the manifest of what is left (what
# install copies and uninstall removes).  A Makefile change re-runs stage
# (not build) because LICENSE, LICENSE_FILE, WWW or STAGE_REMOVE may change.
stage: $(COOKIE_STAGE)
$(COOKIE_STAGE): $(COOKIE_BUILD) $(MASTERDIR)/Makefile
	@echo "===> Staging $(PKGNAME)"
	@umask 022 && rm -rf '$(STAGEDIR)' && mkdir -p '$(STAGEDIR)'
	umask 022 && $(STAGE_CMD)
	$(if $(strip $(POST_STAGE_CMD)),umask 022 && $(POST_STAGE_CMD),@:)
	@sh '$(SCRIPTSDIR)/stage.sh' '$(STAGEDIR)' '$(PREFIX)' '$(SHA256)' '$(STAGE_MANIFEST)' \
		'$(LICENSE_FILE)' '$(WRKSRC)' '$(PORTNAME)' '$(DISTVERSION)' '$(LICENSE)' '$(WWW)' \
		$(STAGE_REMOVE)
	@touch '$@'

# The package's description (+META), made from the stage.  It is a file: made
# again when the stage is, or when the port's Makefile changes (the comment,
# the dependencies); the name of each port needed is asked of that port
# (show-portname).
ABI ?= zedbsd:$(shell uname -r | sed 's/\..*//')
# The include directory that holds the base ABI version (KERN_ABI_VERSION,
# in uapi/abi.h and sys/abi.h) of the system the package is built against:
# the target's sysroot in a cross build, the system's own otherwise.
BASE_ABI_INCLUDE ?= $(if $(ZPORTS_CROSS),$(ZEDBSD_CROSS_SYSROOT))/usr/include
META_MAKE := $(MAKE)
STAGE_META := $(WRKDIR)/+META

meta: $(STAGE_META)
$(STAGE_META): $(COOKIE_STAGE) $(MASTERDIR)/Makefile
	@sh '$(SCRIPTSDIR)/meta.sh' '$(STAGE_META)' '$(STAGEDIR)' '$(PORTSDIR)' '$(META_MAKE)' \
		'$(PORTNAME)' '$(PKGNAME)' '$(PKGORIGIN)' '$(ARCH)' '$(ABI)' '$(BASE_ABI_INCLUDE)' '$(PREFIX)' \
		'$(COMMENT)' '$(WWW)' '$(LICENSE)' $(LIB_DEPENDS) $(RUN_DEPENDS)

# Written to the record DESTDIR/PKG_DBDIR/NAME (Mk/scripts/install.sh).
install: $(if $(ZPORTS_CROSS),check-destdir) meta
	@$(MAKE) -s depends-lib depends-run
	@sh '$(SCRIPTSDIR)/install.sh' install '$(DESTDIR)' '$(PKG_DBDIR)' '$(PORTNAME)' \
		'$(PKGNAME)' '$(PKGORIGIN)' '$(STAGEDIR)' '$(STAGE_MANIFEST)' '$(STAGE_META)' \
		'$(SHA256)'

uninstall deinstall: $(if $(ZPORTS_CROSS),check-destdir)
	@sh '$(SCRIPTSDIR)/install.sh' uninstall '$(DESTDIR)' '$(PKG_DBDIR)' '$(PORTNAME)' \
		'$(PKGNAME)' '$(PKGORIGIN)' '' '' '' '$(SHA256)'

reinstall:
	@$(MAKE) uninstall
	@$(MAKE) install

# A package: the stage with +META and +MANIFEST first, as a
# gzip-compressed ustar file (Mk/scripts/package.sh).  It is a file, made
# again only when the stage (or +META) is newer, so that make package and make
# upload do not rebuild a package already made.  Its bytes depend on the
# stage alone (not on the date, the builder or the order of a directory):
# every member's time is SOURCE_DATE_EPOCH (the standard variable of
# reproducible builds, seconds since the epoch; when it is not set, the time of
# the newest file of the source archive, which Mk/scripts/epoch.sh writes at
# the extraction, or 1 for a port with no source), the owner is root, and the
# stage and the package are made under umask 022 so that the modes of what
# the install creates are the same for every builder.
PKGFILE := $(PACKAGES)/$(ARCH)/$(PKGNAME).tar.gz

package: $(PKGFILE)
	@echo "===> $(PKGFILE)"
$(PKGFILE): $(COOKIE_STAGE) $(STAGE_META)
	@echo "===> Packaging $(PKGNAME)"
	@umask 022 && mkdir -p '$(PACKAGES)/$(ARCH)'
	@umask 022 && env $(if $(SOURCE_DATE_EPOCH),SOURCE_DATE_EPOCH='$(SOURCE_DATE_EPOCH)') sh '$(SCRIPTSDIR)/package.sh' \
		'$(STAGEDIR)' '$(STAGE_MANIFEST)' '$(STAGE_META)' '$(PAX)' '$(GZIP)' '$(PKGFILE)' '$(WRKDIR)/.source-date-epoch' \
		|| { echo "$(PKGORIGIN): package failed" >&2; exit 1; }

# Put the package and its SHA-256 in the release bucket and update the
# index there.  This publishes them: see Mk/scripts/upload.sh for the
# environment it needs.
upload: package
	@UPLOAD_DRY_RUN='$(UPLOAD_DRY_RUN)' INDEX_BASE_ABI='$(INDEX_BASE_ABI)' FETCH='$(FETCH)' sh '$(SCRIPTSDIR)/upload.sh' \
		'$(PKGFILE)' \
		'packages/$(ARCH)/$(PKGNAME).tar.gz' '$(SHA256)' '$(UPLOAD_TOOL)' '$(STAGE_META)'

clean:
	@rm -rf '$(WRKDIR)'

distclean: clean
	@for f in $(DISTFILES) ''; do [ -n "$$f" ] || continue; rm -f '$(DISTDIR)/'"$$f"; done

show-depends:
	@echo 'extract: $(EXTRACT_DEPENDS)'
	@echo 'build: $(BUILD_DEPENDS)'
	@echo 'lib: $(LIB_DEPENDS)'
	@echo 'run: $(RUN_DEPENDS)'
	@echo 'base: $(BASE_DEPENDS)'

# The name of the package (the name a dependency is recorded by).
show-portname:
	@echo '$(PORTNAME)'

describe:
	@echo '$(PKGORIGIN)|$(PKGNAME)|$(COMMENT)|$(LIB_DEPENDS)|$(BUILD_DEPENDS)|$(RUN_DEPENDS)|$(LICENSE)'
