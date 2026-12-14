#!/bin/sh
# zedBSD-ports: www/chromium's build from the release tarball.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: build.sh WRKSRC BUILDDIR ARGS_TEMPLATE GN NINJA LLVM SYSROOT DYNAMIC CPU JOBS TARGET...
#
# Writes BUILDDIR/args.gn from ARGS_TEMPLATE (@LLVM@, @TARGET_CPU@,
# @SYSROOT@ and @DYNAMIC@ are replaced), runs gn gen and then ninja for
# the TARGETs.  LLVM is the directory of the compiler (clang, lld,
# llvm-ar); SYSROOT is the target's, and DYNAMIC the directory holding the
# libraries chrome links against (libkeiland.so, libvulkan.so,
# libwayland-client.so).  gn gen is run each time (it is quick); ninja then
# builds only what changed.
set -eu
wrksrc=$1 builddir=$2 template=$3 gn=$4 ninja=$5 llvm=$6 sysroot=$7 dynamic=$8 cpu=$9
shift 9
jobs=$1
shift

for lib in libkeiland.so libvulkan.so libwayland-client.so; do
	[ -e "$dynamic/$lib" ] || { echo "build: no $dynamic/$lib" >&2; exit 1; }
done
[ -x "$llvm/clang" ] || { echo "build: no $llvm/clang" >&2; exit 1; }

# GN's clang_base_path is the LLVM tree (the directory that holds bin/), and
# LLVM is the bin directory of it.
llvmroot=${llvm%/bin}

mkdir -p "$builddir"
sed -e "s|@LLVM@|$llvmroot|" -e "s|@TARGET_CPU@|$cpu|" \
	-e "s|@SYSROOT@|$sysroot|" -e "s|@DYNAMIC@|$dynamic|" \
	"$template" > "$builddir/args.gn.new"
mv -f "$builddir/args.gn.new" "$builddir/args.gn"

cd "$wrksrc"
"$gn" gen "$builddir" --root-target=//chrome:chrome
"$ninja" -C "$builddir" -j "$jobs" "$@"
