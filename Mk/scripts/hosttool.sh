#!/bin/sh
# zedBSD-ports: find a program of the host for a cross build.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: hosttool.sh NAME
#
# Prints the path of the host's program that stands for the port's program
# NAME (the last part of a BUILD_DEPENDS file such as bin/gmake), and fails
# when the host has none.  gmake is the host's gmake, or its make when that
# is GNU make.  Anything else is the program of that name on PATH.
set -eu
name=$1
case $name in
gmake)
	command -v gmake && exit 0
	if command -v make > /dev/null && make --version 2> /dev/null | grep -q 'GNU Make'; then
		command -v make
		exit 0
	fi
	exit 1 ;;
*)
	command -v "$name" ;;
esac
