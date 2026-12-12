#!/bin/sh
# zedBSD-ports: make a package from a port's stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: [SOURCE_DATE_EPOCH=SECONDS] package.sh STAGEDIR MANIFEST META PAX GZIP OUTPUT [EPOCHFILE]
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
#     SOURCE_DATE_EPOCH (whole seconds since the epoch; when the environment
#     has none, the number in EPOCHFILE, which Mk/scripts/epoch.sh writes
#     at the extraction (the newest file of the source); 1 when that is
#     missing too) just before the archive is written, so the archive's times do
#     not depend on when the port was built.  Nothing reads them back: the
#     manifest holds modes and digests, not times.  (cp -p of the stage, as
#     make install does, then gives the installed files this time too.)
#     A touch that cannot set the time of a link itself (zedBSD's base touch
#     follows links) leaves the links' times as the build made them.
#   - gzip is run with -n, so its header holds no time and no file name;
#   - the owner is root and the group is wheel (0): the pax is told so with
#     -o uid=0 -o gid=0 -o uname=root -o gname=wheel, and is given the names
#     to archive, sorted (+META and +MANIFEST first), on its standard input
#     with -d, so that it writes those entries and no others in that order.
#     The base system's pax and Mk/scripts/hostpax.sh both take this
#     command line, which is found out by a trial write.  A pax that does
#     not (an older base system) is given the top-level names instead and
#     writes the owner of the files, the builder, and the directories in the
#     order the file system gives.
#   - the modes are the stage's, made under umask 022 (this script sets it for
#     what it writes; Mk/port.mk does for the stage).
set -eu
umask 022
stagedir=$1 manifest=$2 meta=$3 pax=$4 gzip=$5 output=$6 epochfile=${7:-}
epoch=${SOURCE_DATE_EPOCH:-}
if [ -z "$epoch" ] && [ -n "$epochfile" ] && [ -f "$epochfile" ]; then
	read -r epoch < "$epochfile" || :
fi
epoch=${epoch:-1}
case $epoch in
''|*[!0-9]*)
	echo "package: SOURCE_DATE_EPOCH is not a number of seconds: $epoch" >&2
	exit 1 ;;
esac

tmp=$output.tmp
failed=$output.failed
probe=$stagedir/.zports-probe-link
names=$output.names
rm -f "$failed" "$tmp" "$names" "$names.raw"

cleanup() {
	rm -f "$stagedir/+META" "$stagedir/+MANIFEST" "$probe" "$stagedir/.zports-probe-absent" "$names" "$names.raw"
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

# Whether this pax takes the command line that makes the owner and the order
# independent of the builder: a one-name trial write, to nowhere.  A pax
# without -d or -o refuses it with a usage error.
owner='-o uid=0 -o gid=0 -o uname=root -o gname=wheel'
if (cd "$stagedir" && printf '+META\n' | $pax -w -d -x ustar $owner > /dev/null 2>&1); then
	# Every entry of the stage but the top directory, as a name without
	# its leading ./, in the byte order of the whole name (a directory
	# comes before what is in it), +META and +MANIFEST first.  A name
	# with a newline cannot be in a list of lines.
	if [ -n "$(cd "$stagedir" && find . -name '*
*' -print)" ]; then
		echo "package: a name in the stage contains a newline" >&2
		exit 1
	fi
	(cd "$stagedir" && find .) > "$names.raw"
	sed -e '/^\.$/d' -e 's|^\./||' "$names.raw" > "$names.raw.2"
	mv "$names.raw.2" "$names.raw"
	{
		printf '+META\n+MANIFEST\n'
		grep -v -x -e '+META' -e '+MANIFEST' "$names.raw" | LC_ALL=C sort
	} > "$names"
	if (cd "$stagedir" && { $pax -w -d -x ustar $owner < "$names" || : > "$failed"; }) \
		| $gzip -9 -n -c > "$tmp" && [ ! -e "$failed" ]; then
		mv "$tmp" "$output"
		exit 0
	fi
	rm -f "$tmp" "$failed"
	exit 1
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
