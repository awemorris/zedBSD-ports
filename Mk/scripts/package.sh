#!/bin/sh
# zedBSD-ports: make a package from a port's stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: package.sh STAGEDIR MANIFEST META PAX GZIP OUTPUT
#
# OUTPUT is a gzip-compressed ustar archive of the stage with +META and
# +MANIFEST as its first two members (a reader takes the package's
# description from the start of the file, without unpacking the rest), then
# the stage's own top-level entries.  It is written under a temporary name
# and renamed when it is whole.
set -eu
stagedir=$1 manifest=$2 meta=$3 pax=$4 gzip=$5 output=$6

tmp=$output.tmp
failed=$output.failed
rm -f "$failed"
cp "$meta" "$stagedir/+META"
cp "$manifest" "$stagedir/+MANIFEST"

cleanup() {
	rm -f "$stagedir/+META" "$stagedir/+MANIFEST"
}

set -- +META +MANIFEST
for entry in $(cd "$stagedir" && ls -A); do
	case $entry in
	+META|+MANIFEST) ;;
	*) set -- "$@" "$entry" ;;
	esac
done

if (cd "$stagedir" && { $pax -w -x ustar "$@" || : > "$failed"; }) \
	| $gzip -9 -c > "$tmp" && [ ! -e "$failed" ]; then
	mv "$tmp" "$output"
	cleanup
else
	rm -f "$tmp" "$failed"
	cleanup
	exit 1
fi
