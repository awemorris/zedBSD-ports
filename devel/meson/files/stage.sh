#!/bin/sh
# zedBSD-ports: devel/meson: install the package and the start script.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
#   sh stage.sh WRKSRC STAGE_PREFIX PREFIX PYTHON
#
# PYTHON is the name of the interpreter's directory in PREFIX/lib.
set -e
src=$1 dest=$2 prefix=$3 python=$4
site=$dest/lib/$python/site-packages

mkdir -p "$dest/bin" "$site"
cp -R "$src/mesonbuild" "$site/mesonbuild"
find "$site/mesonbuild" -name __pycache__ -exec rm -rf {} + 2>/dev/null || true

cat > "$dest/bin/meson" <<X
#!$prefix/bin/python3
import sys
from mesonbuild import mesonmain
sys.exit(mesonmain.main())
X
chmod 755 "$dest/bin/meson"

# The byte code, so that the package owns it (the file is made by whoever
# runs meson first, otherwise).
if [ -x "$prefix/bin/python3" ]; then
	"$prefix/bin/python3" -m compileall -q -d "$prefix/lib/$python/site-packages/mesonbuild" \
		"$site/mesonbuild" >/dev/null
fi
