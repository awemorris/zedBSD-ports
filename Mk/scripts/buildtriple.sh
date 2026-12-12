#!/bin/sh
# zedBSD-ports: the triple of the machine that builds, for --build=.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: buildtriple.sh WRKSRC [CC_FOR_BUILD]
#
# An autoconf cross build is told both machines.  The build machine's name
# is what the tree's own config.guess says (Mk/scripts/autotools.sh leaves
# its answer for any system but zedBSD to the original); a tree without one
# gets the host compiler's -dumpmachine.
set -eu
wrksrc=$1 cc=${2:-cc}

guess=$(find "$wrksrc" -name config.guess -type f | sort | head -n 1)
if [ -n "$guess" ] && triple=$(sh "$guess" 2> /dev/null) && [ -n "$triple" ]; then
	echo "$triple"
elif triple=$($cc -dumpmachine 2> /dev/null) && [ -n "$triple" ]; then
	echo "$triple"
else
	echo "buildtriple: cannot tell the build machine (no config.guess, no $cc -dumpmachine)" >&2
	exit 1
fi
