#!/bin/sh
# zedBSD-ports: make a package from a port's stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: [SOURCE_DATE_EPOCH=SECONDS] package.sh STAGEDIR MANIFEST META PAX GZIP OUTPUT
#
# OUTPUT is a gzip-compressed ustar archive of the stage with +META and
# +MANIFEST as its first two members (a reader takes the package's
# description from the start of the file, without unpacking the rest), then
# the stage's own top-level entries in name order.  It is written under a
# temporary name and renamed when it is whole.
#
# The same stage gives the same bytes:
#
#   - the time of every file, directory and link in the stage is set to
#     SOURCE_DATE_EPOCH (whole seconds since the epoch; 1 when it is not
#     set) just before the archive is written, so the archive's times do
#     not depend on when the port was built.  Nothing reads them back: the
#     manifest holds modes and digests, not times.  (cp -p of the stage, as
#     make install does, then gives the installed files this time too.)
#     A touch that cannot set the time of a link itself (zedBSD's base touch
#     follows links) leaves the links' times as the build made them.
#   - gzip is run with -n, so its header holds no time and no file name;
#   - the owner is root and the group is 0: the pax is told so when it can
#     be (Mk/scripts/hostpax.sh does); the base system's pax writes the
#     owner of the files, the builder, and lists a directory in the order
#     the file system gives, which these options cannot change.
set -eu
stagedir=$1 manifest=$2 meta=$3 pax=$4 gzip=$5 output=$6
epoch=${SOURCE_DATE_EPOCH:-1}
case $epoch in
''|*[!0-9]*)
	echo "package: SOURCE_DATE_EPOCH is not a number of seconds: $epoch" >&2
	exit 1 ;;
esac

tmp=$output.tmp
failed=$output.failed
probe=$stagedir/.zports-probe-link
rm -f "$failed" "$tmp"

cleanup() {
	rm -f "$stagedir/+META" "$stagedir/+MANIFEST" "$probe" "$stagedir/.zports-probe-absent"
}
trap cleanup EXIT

cp "$meta" "$stagedir/+META"
cp "$manifest" "$stagedir/+MANIFEST"
chmod 644 "$stagedir/+META" "$stagedir/+MANIFEST"

# The times.  A link's own time needs touch -h; one that follows links
# instead would create the target of a dangling link, which is what the
# probe finds out (in the stage, removed above).
(cd "$stagedir" && find . ! -type l -exec touch -d "@$epoch" {} +)
ln -s .zports-probe-absent "$probe"
touch -h -d "@$epoch" "$probe" 2> /dev/null || :
if [ ! -e "$stagedir/.zports-probe-absent" ]; then
	rm -f "$probe"
	(cd "$stagedir" && find . -type l -exec touch -h -d "@$epoch" {} +)
else
	rm -f "$probe" "$stagedir/.zports-probe-absent"
	echo "package: this touch cannot set the time of a symbolic link; the links keep their times" >&2
fi

# +META and +MANIFEST, then the rest in the byte order of the names.
set -- +META +MANIFEST
for entry in $(cd "$stagedir" && LC_ALL=C ls -A); do
	case $entry in
	+META|+MANIFEST) ;;
	*) set -- "$@" "$entry" ;;
	esac
done

if (cd "$stagedir" && { $pax -w -x ustar "$@" || : > "$failed"; }) \
	| $gzip -9 -n -c > "$tmp" && [ ! -e "$failed" ]; then
	mv "$tmp" "$output"
else
	rm -f "$tmp" "$failed"
	exit 1
fi
