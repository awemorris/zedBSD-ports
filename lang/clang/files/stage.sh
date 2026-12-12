#!/bin/sh
# zedBSD-ports: lang/clang's install into the stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh FROM ROOT PREFIX FILESDIR
#
# FROM is the install of the build that the cache holds (its stage/usr), made
# for /usr; ROOT is the stage's PREFIX.  Only the compiler, the linker, the
# few tools and the libraries they need are taken; the rest of the install
# (the other tools, the headers and static libraries of LLVM, cmake files)
# is not a part of this package.
set -eu
from=$1 root=$2 prefix=$3 filesdir=$4

version=23

[ -x "$from/bin/clang-$version" ] || {
	echo "stage: no $from/bin/clang-$version in the cache" >&2; exit 1; }

bin=$root/bin lib=$root/lib resource=$root/lib/clang/$version/include
mkdir -p "$bin" "$lib" "$resource"

# clang decides what language it is compiling from the name it was run as, so
# the C++ driver is a link to it under the other name.  clang itself is a
# copy of clang-23, not a link, so that the directory the driver takes its
# configuration file and its resource directory from is this one.
cp -p "$from/bin/clang-$version" "$bin/clang"

# The real programs (the others are links to them, below).
for tool in lld llvm-ar llvm-nm llvm-objcopy llvm-objdump llvm-readobj \
    lldb lldb-server; do
	[ -f "$from/bin/$tool" ] || { echo "stage: no $from/bin/$tool in the cache" >&2; exit 1; }
	cp -p "$from/bin/$tool" "$bin/$tool"
done

# The shared libraries, under the names the loader is asked for (their
# sonames).  liblldb is a link to its versioned file in the build.
for library in libLLVM.so.23.1 libclang-cpp.so.23.1 liblldb.so.23.1; do
	cp -pL "$from/lib/$library" "$lib/$library"
done

# The headers the compiler supplies for itself (stddef.h, stdarg.h, the
# intrinsics and the rest), which belong to the compiler rather than to the C
# library.  Only the headers of the top directory: the wrappers of other
# languages and targets (CUDA, OpenMP, PowerPC) are not used here.
for header in "$from/lib/clang/$version/include/"*.h; do
	cp -p "$header" "$resource/"
done

# The names the tools are known by.  ld is the name a link is asked for by,
# and cc and c++ the names of the compilers that build systems look for; a
# link rather than a script that runs the tool, since a configure runs cc
# hundreds of times.
ln -s clang "$bin/clang++"
ln -s clang "$bin/cc"
ln -s clang++ "$bin/c++"
ln -s lld "$bin/ld.lld"
ln -s ld.lld "$bin/ld"
ln -s llvm-ar "$bin/llvm-ranlib"
ln -s llvm-objcopy "$bin/llvm-strip"
ln -s llvm-readobj "$bin/llvm-readelf"

# The driver reads this file when it runs as clang++ (beside the program).
sed "s|@PREFIX@|$prefix|g" "$filesdir/clang++.cfg.in" > "$bin/clang++.cfg"

# Owner writes, everyone reads; executable only the programs and libraries.
chmod 755 "$bin/clang" "$bin/lld" "$bin/llvm-ar" "$bin/llvm-nm" \
	"$bin/llvm-objcopy" "$bin/llvm-objdump" "$bin/llvm-readobj" \
	"$bin/lldb" "$bin/lldb-server"
chmod 755 "$lib/libLLVM.so.23.1" "$lib/libclang-cpp.so.23.1" "$lib/liblldb.so.23.1"
chmod 644 "$bin/clang++.cfg"
chmod -R u+rwX,go+rX,go-w "$root"
