#!/bin/sh
# zedBSD-ports: the time a package's members are given, from the source.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: epoch.sh WRKDIR WRKSRC
#
# Run right after the extraction.  Writes WRKDIR/.source-date-epoch: the
# newest modification time, in seconds since the epoch, of a regular file of
# the extracted tree WRKSRC.  package.sh gives it to the members of the
# package (the standard SOURCE_DATE_EPOCH of reproducible builds) when the
# environment has none.
#
# The same archive gives the same number: extract.sh puts back the times the
# archive holds, and this runs before the patches, which are new files with
# the time of the build.  A tree with no regular file (no source archive)
# gets no file, and the package falls back to 1.
#
# The times are read with stat -c %Y, which the base system's stat and the
# host's (GNU) both take, through find -exec ... +, so that a large tree is
# a few invocations and not a process for each file.
set -eu
wrkdir=$1 wrksrc=$2

rm -f "$wrkdir/.source-date-epoch"
[ -d "$wrksrc" ] || exit 0

newest=$(find "$wrksrc" -type f -exec stat -c %Y {} + 2> /dev/null | LC_ALL=C sort -rn | head -n 1)
case $newest in
''|*[!0-9]*) exit 0 ;;
esac
# 0 would read as "not set" to the reader of an environment variable.
[ "$newest" -ge 1 ] || newest=1
echo "$newest" > "$wrkdir/.source-date-epoch"
echo "===> Newest source file: $newest"
