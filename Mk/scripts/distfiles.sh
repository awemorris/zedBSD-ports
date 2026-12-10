#!/bin/sh
# zedBSD-ports: fetch the distfiles of a port and check them against distinfo.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: distfiles.sh fetch|checksum DISTDIR DISTINFO FETCH SHA256 SITES FILE...
#
# A file is accepted only when its size and SHA-256 are those distinfo
# records ("SIZE (FILE) = N", "SHA256 (FILE) = HEX").  fetch tries the
# sites in order and keeps the first copy that is accepted; checksum only
# checks what DISTDIR has.
set -eu
mode=$1 distdir=$2 distinfo=$3 fetch=$4 sha256=$5 sites=$6
shift 6

[ -f "$distinfo" ] || { echo "distfiles: no $distinfo" >&2; exit 1; }

# The value distinfo records for a file: $1 = SIZE or SHA256, $2 = file.
recorded() {
	awk -v key="$1" -v name="($2)" '$1 == key && $2 == name && $3 == "=" { print $4 }' "$distinfo"
}

# Whether $1 (a path) is the file $2 as recorded.
accepted() {
	size=$(wc -c < "$1" | tr -d ' ')
	digest=$($sha256 "$1" | awk '{ print $1 }')
	[ "$size" = "$(recorded SIZE "$2")" ] && [ "$digest" = "$(recorded SHA256 "$2")" ]
}

mkdir -p "$distdir"
for file in "$@"; do
	[ -n "$(recorded SHA256 "$file")" ] && [ -n "$(recorded SIZE "$file")" ] || {
		echo "distfiles: $distinfo records no SIZE and SHA256 of $file" >&2; exit 1; }
	path=$distdir/$file
	if [ -f "$path" ]; then
		accepted "$path" "$file" && { [ "$mode" = fetch ] || echo "===> $file: size and SHA-256 match"; continue; }
		echo "distfiles: $path is not the recorded file" >&2
		[ "$mode" = fetch ] || exit 1
		mv -f "$path" "$path.rejected"
	fi
	[ "$mode" = fetch ] || { echo "distfiles: $path is missing" >&2; exit 1; }
	done_=
	for site in $sites; do
		echo "===> Fetching $site$file"
		if $fetch -o "$path.part" "$site$file" && accepted "$path.part" "$file"; then
			mv -f "$path.part" "$path"
			done_=y
			break
		fi
		echo "distfiles: $site$file failed or is not the recorded file" >&2
		rm -f "$path.part"
	done
	[ -n "$done_" ] || { echo "distfiles: no site gave $file" >&2; exit 1; }
done
