#!/bin/sh
# zedBSD-ports: archivers/bzip2's install into the stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh WRKSRC ROOT VERSION PREFIX
#
# ROOT is the stage's PREFIX.  The upstream Makefile's install puts in the
# static library and the static programs; the port installs the shared
# library (libbz2.so.1.0, its SONAME) and the programs linked against it
# instead, with the scripts, the header, the man pages and a bzip2.pc.
set -eu
wrksrc=$1 root=$2 version=$3 prefix=$4
cd "$wrksrc"
mkdir -p "$root/bin" "$root/lib/pkgconfig" "$root/include" "$root/share/man/man1"

cp bzip2-shared "$root/bin/bzip2"
cp bzip2recover "$root/bin/bzip2recover"
ln -s bzip2 "$root/bin/bunzip2"
ln -s bzip2 "$root/bin/bzcat"
for script in bzgrep bzmore bzdiff; do
	cp "$script" "$root/bin/$script"
done
ln -s bzgrep "$root/bin/bzegrep"
ln -s bzgrep "$root/bin/bzfgrep"
ln -s bzmore "$root/bin/bzless"
ln -s bzdiff "$root/bin/bzcmp"
chmod 755 "$root"/bin/bzip2 "$root"/bin/bzip2recover "$root"/bin/bzgrep \
	"$root"/bin/bzmore "$root"/bin/bzdiff

cp "libbz2.so.$version" "$root/lib/libbz2.so.$version"
chmod 755 "$root/lib/libbz2.so.$version"
ln -s "libbz2.so.$version" "$root/lib/libbz2.so.1.0"
ln -s "libbz2.so.$version" "$root/lib/libbz2.so"

cp bzlib.h "$root/include/bzlib.h"
for page in bzip2.1 bzgrep.1 bzmore.1 bzdiff.1; do
	cp "$page" "$root/share/man/man1/$page"
done
chmod 644 "$root"/include/bzlib.h "$root"/share/man/man1/*.1

cat > "$root/lib/pkgconfig/bzip2.pc" <<PC
prefix=$prefix
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: bzip2
Description: A file compression library
Version: $version
Libs: -L\${libdir} -lbz2
Cflags: -I\${includedir}
PC
chmod 644 "$root/lib/pkgconfig/bzip2.pc"
