#!/bin/sh
# zedBSD-ports: www/chromium's install into the stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh cache WRKDIR ROOT PREFIX FILESDIR
#        stage.sh build BUILDDIR ROOT PREFIX FILESDIR STRIP READELF
#
# ROOT is the stage's PREFIX.  The browser goes to ROOT/lib/chromium and
# the command that starts it to ROOT/bin/chromium.
#
# cache: WRKDIR holds the prebuilt tree (stage/usr/lib/chromium), which was
# made for /usr/lib/chromium and is moved to ROOT/lib/chromium.
# build: the files come from the GN build directory BUILDDIR, as the cached
# tree was made from it.  STRIP and READELF default to the system's.
set -eu
mode=$1 src=$2 root=$3 prefix=$4 filesdir=$5
lib=$root/lib/chromium

mkdir -p "$root/bin" "$lib"

case $mode in
cache)
	from=$src/stage/usr/lib/chromium
	[ -x "$from/chrome" ] || { echo "stage: no $from/chrome in the cache" >&2; exit 1; }
	cp -pR "$from/." "$lib/" ;;
build)
	strip=${6:-strip} readelf=${7:-readelf}
	mkdir -p "$lib/locales" "$lib/resources"
	cp -p "$src/chrome" "$lib/chrome"
	$strip --strip-unneeded "$lib/chrome"
	needed=$($readelf -d "$lib/chrome" | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p')
	for name in libkeiland.so libvulkan.so libwayland-client.so libc.so; do
		case " $(echo $needed) " in *" $name "*) ;; *)
			echo "stage: chrome does not need $name" >&2; exit 1 ;; esac
	done
	for f in chrome_100_percent.pak chrome_200_percent.pak icudtl.dat resources.pak snapshot_blob.bin; do
		cp -p "$src/$f" "$lib/$f"
	done
	for p in "$src"/locales/*.pak; do
		case $p in *_FEMININE.pak|*_MASCULINE.pak|*_NEUTER.pak) continue ;; esac
		cp -p "$p" "$lib/locales/"
	done
	cp -pR "$src/resources/." "$lib/resources/" ;;
*)
	echo "stage: unknown mode $mode" >&2; exit 1 ;;
esac

# Owner writes, everyone reads; the executable bit only where it was set.
chmod -R u+rwX,go+rX,go-w "$lib"
chmod 755 "$lib/chrome"

sed "s|@PREFIX@|$prefix|g" "$filesdir/chromium.sh.in" > "$root/bin/chromium"
chmod 755 "$root/bin/chromium"
