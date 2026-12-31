# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

#
# The shared settings of every port, and the targets of the whole tree.
#
# The tree is built on zedBSD itself, with the make of the base system
# (/usr/bin/make): this file and Mk/*.mk use only what that make has (the
# POSIX rules, ifeq/ifdef, define, and the functions of make(1)).  A port
# whose upstream build needs GNU make depends on devel/gmake.  A cross build
# on another system (Mk/host.mk) is run by that system's GNU make.
#
# A port's Makefile includes Mk/port.mk, which reads this file with
# ZPORTS_SETTINGS_ONLY set: only the settings below are taken from it then,
# not the targets of the whole tree.  A setting is overridden on the
# command line (make PREFIX=/opt), in the environment, or in local.mk
# beside this file (not kept in git).
#

################################################
# Settings
################################################

# The top of the tree (this file's directory).
PORTSDIR ?= $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
# Fixed now: MAKEFILE_LIST grows with each file included below.
PORTSDIR := $(PORTSDIR)

-include $(PORTSDIR)/local.mk

# A cross build (ZEDBSD_CROSS_ENV, or ZEDBSD_CROSS_TRIPLE in the environment)
# takes the host's tools and the zedBSD toolchain: Mk/host.mk.  It is read
# before the defaults below, which then leave what it set.
ifneq ($(strip $(ZEDBSD_CROSS_ENV)$(ZEDBSD_CROSS_TRIPLE)),)
include $(PORTSDIR)/Mk/host.mk
endif

# Where the ports install, and where they find the ports they need.
PREFIX ?= /usr/local
LOCALBASE ?= /usr/local

# The record of the installed ports (under DESTDIR).
PKG_DBDIR ?= /var/pkg/db

# The downloaded archives, the work trees and the packages made.
DISTDIR ?= $(PORTSDIR)/distfiles
WRKDIRPREFIX ?= $(PORTSDIR)/work
PACKAGES ?= $(PORTSDIR)/packages

# A site tried before a port's own MASTER_SITES (a mirror of the archives).
MASTER_SITE_OVERRIDE ?=

# The compilers (the clang package: cc and clang++; there is no c++)
# and the jobs an upstream build may run.
# make's own default of CXX is c++, so a default value is replaced too.
ifeq ($(origin CC),default)
CC := cc
endif
CC ?= cc
ifeq ($(origin CXX),default)
CXX := clang++
endif
CXX ?= clang++
MAKE_JOBS ?= 1

# The programs the framework runs (the base system's).  SHA256 prints a
# file's digest as its first field (cksum -a sha256 does on zedBSD; on
# another system use SHA256=sha256sum).
FETCH ?= fetch
SHA256 ?= cksum -a sha256
PATCH ?= patch
PAX ?= pax
GZIP ?= gzip

# make upload: the tool that puts a package in the bucket (auto, curl or
# fetch), and yes to only print what would be uploaded.
UPLOAD_TOOL ?= auto
UPLOAD_DRY_RUN ?= no

# make upload: yes adds a tenth field, the package's base-abi, to its line of
# the INDEX.  Switch it on only after a zedBSD release whose pkg accepts more
# than nine INDEX fields is out and the systems that matter have upgraded to
# it; an older pkg requires exactly nine fields and would refuse the whole
# INDEX.
INDEX_BASE_ABI ?= no

# make publish (on the build host, see Mk/scripts/publish.sh): the zedBSD
# tree whose cross toolchain builds the packages (it has no default: give it
# on the command line or in local.mk), its platform (the name of
# `make PLATFORM=` there; x86_64 for ARCH x86_64, required for another
# ARCH), and yes to only print the ports that would be published.
ZEDBSD_TREE ?=
ZEDBSD_PLATFORM ?=
PUBLISH_DRY_RUN ?= no

################################################
# The targets of the whole tree
################################################

ifndef ZPORTS_SETTINGS_ONLY

# Every port: a directory GENRE/NAME with a Makefile.  attic/ holds recipes
# kept as references; they are not ports and nothing builds them.
PORT_ORIGINS := $(sort $(filter-out attic/%,$(patsubst $(PORTSDIR)/%/Makefile,%,\
	$(wildcard $(PORTSDIR)/*/*/Makefile))))

.PHONY: all list index fetch-all checksum-all clean-all publish

all: list

list:
	@for origin in $(PORT_ORIGINS); do echo "$$origin"; done

# INDEX: origin|package|version|comment|lib-depends|build-depends|run-depends|license
index:
	@: > '$(PORTSDIR)/INDEX.tmp'
	@for origin in $(PORT_ORIGINS); do \
		$(MAKE) -s --no-print-directory -C "$(PORTSDIR)/$$origin" describe >> '$(PORTSDIR)/INDEX.tmp' || exit 1; \
	done
	@mv '$(PORTSDIR)/INDEX.tmp' '$(PORTSDIR)/INDEX'

fetch-all checksum-all clean-all:
	@for origin in $(PORT_ORIGINS); do \
		$(MAKE) -C "$(PORTSDIR)/$$origin" $(patsubst %-all,%,$@) || exit 1; \
	done

# Build the ports that changed since the last publish for ARCH, cross for
# zedBSD, and upload their packages (Mk/scripts/publish.sh).  This
# publishes: the credentials are in the environment (R2_*).
publish:
	@PORTSDIR='$(PORTSDIR)' MAKE='$(MAKE)' ARCH='$(ARCH)' \
		ZEDBSD_TREE='$(ZEDBSD_TREE)' ZEDBSD_PLATFORM='$(ZEDBSD_PLATFORM)' \
		ZEDBSD_CROSS_ENV='$(ZEDBSD_CROSS_ENV)' PUBLISH_DRY_RUN='$(PUBLISH_DRY_RUN)' \
		UPLOAD_DRY_RUN='$(UPLOAD_DRY_RUN)' INDEX_BASE_ABI='$(INDEX_BASE_ABI)' \
		sh '$(PORTSDIR)/Mk/scripts/publish.sh'

endif
