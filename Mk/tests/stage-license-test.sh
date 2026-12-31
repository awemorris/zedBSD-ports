#!/bin/sh
# zedBSD-ports: tests license indexing and validation in Mk/scripts/stage.sh.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Runs stage.sh against staged trees and fake WRKSRC directories, then
# checks the resulting share/licenses/NAME directory with zedBSD's
# rootfs-licenses.py.  ROOTFS_LICENSES names that program
# (mk/tools/rootfs-licenses.py of a zedBSD tree); without it those checks are
# skipped.
#
# Usage: sh stage-license-test.sh [shell]   (the shell defaults to sh)

SH=${1:-sh}
HERE=$(cd "$(dirname "$0")" && pwd)
STAGE_SH=${STAGE_SH:-$HERE/../scripts/stage.sh}
ROOTFS_LICENSES=${ROOTFS_LICENSES:-}
PYTHON=${PYTHON:-/usr/bin/python3}

if [ ! -x "$PYTHON" ]; then
	PYTHON=$(command -v python3 || true)
fi

if [ -n "${SHA256:-}" ]; then
	sha256=$SHA256
elif command -v sha256sum >/dev/null 2>&1; then
	sha256=sha256sum
else
	sha256='cksum -a sha256'
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/stage-license.XXXXXX") || exit 2
trap 'rm -rf "$WORK"' EXIT HUP INT TERM

"$SH" -n "$STAGE_SH" || { echo "FAIL: syntax"; exit 1; }

fail=0
pass_count=0
fail_count=0

ok() {
	echo "ok   $1"
	pass_count=$((pass_count + 1))
}

bad() {
	echo "FAIL $1: $2"
	fail_count=$((fail_count + 1))
	fail=1
}

# Run rootfs-licenses.py against a copy of STAGEDIR/usr/local/share/licenses.
check_index() {
	case_name=$1
	stagedir=$2
	if [ ! -f "$ROOTFS_LICENSES" ] || [ -z "$PYTHON" ]; then
		echo "skip $case_name (rootfs-licenses.py or python3 missing)"
		return 0
	fi
	checkroot=$WORK/checkroot-$case_name
	rm -rf "$checkroot"
	mkdir -p "$checkroot/usr/share"
	cp -R "$stagedir/usr/local/share/licenses" "$checkroot/usr/share/licenses"
	out=$("$PYTHON" "$ROOTFS_LICENSES" --root "$checkroot" 2>&1) || {
		bad "$case_name (rootfs-licenses.py)" "$out"
		return 1
	}
	if [ -n "$out" ]; then
		bad "$case_name (rootfs-licenses.py output)" "$out"
		return 1
	fi
	return 0
}

make_case() {
	case_name=$1
	stagedir=$WORK/$case_name/stage
	wrksrc=$WORK/$case_name/wrksrc
	manifest=$WORK/$case_name/+MANIFEST
	rm -rf "$WORK/$case_name"
	mkdir -p "$stagedir/usr/local/bin" "$wrksrc"
	printf '#!/bin/sh\n' > "$stagedir/usr/local/bin/tool"
	chmod 755 "$stagedir/usr/local/bin/tool"
}

run_stage() {
	stagedir=$1 manifest=$2 licfiles=$3 wrksrc=$4 name=$5
	ver=$6 lic=$7 www=$8
	shift 8
	"$SH" "$STAGE_SH" "$stagedir" /usr/local "$sha256" "$manifest" \
		"$licfiles" "$wrksrc" "$name" "$ver" "$lic" "$www" "$@"
}

# 1. Three license files (mimics archivers/xz).
make_case three
printf 'copying\n' > "$wrksrc/COPYING"
printf '0bsd\n' > "$wrksrc/COPYING.0BSD"
printf 'gplv2\n' > "$wrksrc/COPYING.GPLv2"
if out=$(run_stage "$stagedir" "$manifest" "COPYING COPYING.0BSD COPYING.GPLv2" \
	"$wrksrc" xz 5.8.5 "0BSD AND GPL-2.0-or-later" "https://tukaani.org/xz/" 2>&1); then
	idx=$stagedir/usr/local/share/licenses/xz/+LICENSE
	want=$(printf 'name=xz\nversion=5.8.5\nlicense=0BSD AND GPL-2.0-or-later\nwww=https://tukaani.org/xz/\nfiles=COPYING COPYING.0BSD COPYING.GPLv2\n')
	got=$(cat "$idx" 2>/dev/null || true)
	if [ "$got" != "$want" ]; then
		bad "three files index" "got [$got] want [$want]"
	elif ! grep -q '/usr/local/share/licenses/xz/+LICENSE' "$manifest" ||
	     ! grep -q '/usr/local/share/licenses/xz/COPYING.0BSD' "$manifest"; then
		bad "three files manifest" "missing license files in manifest"
	elif check_index three "$stagedir"; then
		ok "three files"
	fi
else
	bad "three files" "stage.sh failed: $out"
fi

# 2. License file in a subdirectory of WRKSRC (mimics lang/lua, lang/clang).
make_case subdir
mkdir -p "$wrksrc/doc"
printf 'mit\n' > "$wrksrc/doc/readme.html"
if out=$(run_stage "$stagedir" "$manifest" "doc/readme.html" \
	"$wrksrc" lua 5.4.7 "MIT" "https://www.lua.org/" 2>&1); then
	idx=$stagedir/usr/local/share/licenses/lua/+LICENSE
	want=$(printf 'name=lua\nversion=5.4.7\nlicense=MIT\nwww=https://www.lua.org/\nfiles=readme.html\n')
	got=$(cat "$idx" 2>/dev/null || true)
	if [ "$got" != "$want" ]; then
		bad "subdir file index" "got [$got] want [$want]"
	elif [ ! -f "$stagedir/usr/local/share/licenses/lua/readme.html" ]; then
		bad "subdir file copy" "readme.html not copied"
	elif check_index subdir "$stagedir"; then
		ok "subdir file"
	fi
else
	bad "subdir file" "stage.sh failed: $out"
fi

# 3. Empty LICENSE_FILE (mimics databases/sqlite3): directory and +LICENSE still made.
make_case empty-files
if out=$(run_stage "$stagedir" "$manifest" "" \
	"$wrksrc" sqlite3 3.55.0 "blessing" "https://www.sqlite.org/" 2>&1); then
	idx=$stagedir/usr/local/share/licenses/sqlite3/+LICENSE
	want=$(printf 'name=sqlite3\nversion=3.55.0\nlicense=blessing\nwww=https://www.sqlite.org/\nfiles=\n')
	got=$(cat "$idx" 2>/dev/null || true)
	if [ "$got" != "$want" ]; then
		bad "empty LICENSE_FILE" "got [$got] want [$want]"
	elif check_index empty-files "$stagedir"; then
		ok "empty LICENSE_FILE"
	fi
else
	bad "empty LICENSE_FILE" "stage.sh failed: $out"
fi

# 4. Empty WWW: www= line must not be written.
make_case empty-www
printf 'zlib\n' > "$wrksrc/LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "LICENSE" \
	"$wrksrc" zlib 1.3.2 "Zlib" "" 2>&1); then
	idx=$stagedir/usr/local/share/licenses/zlib/+LICENSE
	want=$(printf 'name=zlib\nversion=1.3.2\nlicense=Zlib\nfiles=LICENSE\n')
	got=$(cat "$idx" 2>/dev/null || true)
	if [ "$got" != "$want" ]; then
		bad "empty WWW" "got [$got] want [$want]"
	elif check_index empty-www "$stagedir"; then
		ok "empty WWW"
	fi
else
	bad "empty WWW" "stage.sh failed: $out"
fi

# 5. Name collision in LICENSE_FILE must fail with exact message.
make_case collision
mkdir -p "$wrksrc/a" "$wrksrc/b"
printf 'a\n' > "$wrksrc/a/LICENSE"
printf 'b\n' > "$wrksrc/b/LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "a/LICENSE b/LICENSE" \
	"$wrksrc" dup 1.0 "MIT" "https://example.org/" 2>&1); then
	bad "name collision" "unexpectedly succeeded"
else
	case $out in
	*"stage: two license files are named LICENSE"*)
		ok "name collision" ;;
	*)
		bad "name collision" "wrong message: $out" ;;
	esac
fi

# 6. Empty LICENSE must fail.
make_case empty-license
printf 'lic\n' > "$wrksrc/LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "LICENSE" \
	"$wrksrc" nolic 1.0 "" "https://example.org/" 2>&1); then
	bad "empty LICENSE" "unexpectedly succeeded"
else
	ok "empty LICENSE"
fi

make_case spaces-license
printf 'lic\n' > "$wrksrc/LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "LICENSE" \
	"$wrksrc" spacelic 1.0 "   " "https://example.org/" 2>&1); then
	bad "spaces-only LICENSE" "unexpectedly succeeded"
else
	ok "spaces-only LICENSE"
fi

# 7. Control characters (newline, tab, CR, DEL) must fail.
nl='
'
tab='	'
cr=$(printf '\r')
del=$(printf '\177')

expect_fail() {
	label=$1
	shift
	make_case "$label"
	printf 'lic\n' > "$wrksrc/LICENSE"
	printf 'extra\n' > "$wrksrc/EXTRA"
	if out=$(run_stage "$stagedir" "$manifest" "$@" 2>&1); then
		bad "$label" "unexpectedly succeeded"
	else
		ok "$label"
	fi
}

expect_fail "newline in WWW"      "LICENSE" "$wrksrc" ctrl1 1.0 "MIT" "https://a${nl}b"
expect_fail "tab in LICENSE"      "LICENSE" "$wrksrc" ctrl2 1.0 "MIT${tab}OR" "https://a"
expect_fail "CR in DISTVERSION"   "LICENSE" "$wrksrc" ctrl3 "1.0${cr}" "MIT" "https://a"
expect_fail "DEL in NAME"         "LICENSE" "$wrksrc" "ctrl4${del}" 1.0 "MIT" "https://a"
expect_fail "tab in LICENSE_FILE" "LICENSE${tab}EXTRA" "$wrksrc" ctrl5 1.0 "MIT" "https://a"

# 8. Forbidden license file names (+LICENSE, trailing slash, dot, dotdot).
make_case bad-plus
printf 'lic\n' > "$wrksrc/+LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "+LICENSE" \
	"$wrksrc" badplus 1.0 "MIT" "" 2>&1); then
	bad "file named +LICENSE" "unexpectedly succeeded"
else
	ok "file named +LICENSE"
fi

make_case bad-subplus
mkdir -p "$wrksrc/sub"
printf 'lic\n' > "$wrksrc/sub/+LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "sub/+LICENSE" \
	"$wrksrc" badsubplus 1.0 "MIT" "" 2>&1); then
	bad "file named sub/+LICENSE" "unexpectedly succeeded"
else
	ok "file named sub/+LICENSE"
fi

make_case bad-slash
mkdir -p "$wrksrc/dir"
if out=$(run_stage "$stagedir" "$manifest" "dir/" \
	"$wrksrc" badslash 1.0 "MIT" "" 2>&1); then
	bad "trailing slash in LICENSE_FILE" "unexpectedly succeeded"
else
	ok "trailing slash in LICENSE_FILE"
fi

make_case bad-dot
if out=$(run_stage "$stagedir" "$manifest" "." \
	"$wrksrc" baddot 1.0 "MIT" "" 2>&1); then
	bad "dot in LICENSE_FILE" "unexpectedly succeeded"
else
	ok "dot in LICENSE_FILE"
fi

make_case bad-dotdot
if out=$(run_stage "$stagedir" "$manifest" ".." \
	"$wrksrc" baddotdot 1.0 "MIT" "" 2>&1); then
	bad "dotdot in LICENSE_FILE" "unexpectedly succeeded"
else
	ok "dotdot in LICENSE_FILE"
fi

# 9. Re-staging does not leave stale files when stagedir is rebuilt.
make_case restage
printf 'lic\n' > "$wrksrc/LICENSE"
if out=$(run_stage "$stagedir" "$manifest" "LICENSE" \
	"$wrksrc" restage 1.0 "MIT" "" 2>&1) &&
   check_index restage "$stagedir"; then
	if [ -e "$stagedir/usr/local/share/licenses/restage/+LICENSE.tmp" ]; then
		bad "restage" "left +LICENSE.tmp behind"
	else
		ok "no leftover temp file"
	fi
else
	bad "restage" "stage.sh failed: $out"
fi

echo "SUMMARY: $pass_count passed, $fail_count failed"
exit "$fail"
