#!/bin/sh
# zedBSD: checks the time zone part of files/chromium.sh.in.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# Runs the launcher with a stand-in for chrome that prints TZ, in several
# cases of the environment and of the timezone file.  Usage: sh
# test-timezone.sh [shell]   (the shell defaults to sh)

SH="${1:-sh}"
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/../files/chromium.sh.in"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/chromium-tz.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT HUP INT TERM

mkdir -p "$WORK/lib/chromium" "$WORK/home"
cat > "$WORK/lib/chromium/chrome" <<'STUB'
#!/bin/sh
echo "TZ=${TZ+set:}${TZ}"
STUB
chmod +x "$WORK/lib/chromium/chrome"
sed "s|@PREFIX@|$WORK|g" "$SRC" > "$WORK/chromium.sh"
"$SH" -n "$WORK/chromium.sh" || { echo "FAIL: syntax"; exit 1; }

fail=0
# run NAME EXPECTED TZ_SETTING FILE_CONTENT(printf format, or NOFILE)
run() {
	name="$1"; want="$2"; tzset="$3"; content="$4"
	file="$WORK/timezone"
	rm -f "$file"
	[ "$content" = NOFILE ] || printf "$content" > "$file"
	case "$tzset" in
	unset) got="$(env -u TZ HOME="$WORK/home" CHROMIUM_TIMEZONE_FILE="$file" "$SH" "$WORK/chromium.sh")" ;;
	*) got="$(env TZ="$tzset" HOME="$WORK/home" CHROMIUM_TIMEZONE_FILE="$file" "$SH" "$WORK/chromium.sh")" ;;
	esac
	# Only the last line is the stand-in's; the launcher prints nothing else.
	if [ "$got" = "$want" ]; then
		echo "ok   $name"
	else
		echo "FAIL $name: want [$want] got [$got]"
		fail=1
	fi
}

run "unset, Olson ID"          "TZ=set:Asia/Tokyo"      unset   'Asia/Tokyo\n'
run "unset, no final newline"  "TZ=set:Asia/Tokyo"      unset   'Asia/Tokyo'
run "empty, Olson ID"          "TZ=set:America/New_York" ""     'America/New_York\n'
run "ID with + - _"            "TZ=set:Etc/GMT+9"       unset   'Etc/GMT+9\n'
run "ID with - and _"          "TZ=set:America/Port-au-Prince" unset 'America/Port-au-Prince\n'
run "set, kept"                "TZ=set:UTC"             UTC     'Asia/Tokyo\n'
run "set to POSIX, kept"       "TZ=set:JST-9"           JST-9   'Asia/Tokyo\n'
run "no file"                  "TZ="                    unset   NOFILE
run "empty file"               "TZ="                    unset   ''
run "empty first line"         "TZ="                    unset   '\nAsia/Tokyo\n'
run "space inside"             "TZ="                    unset   'Asia/To kyo\n'
run "trailing space"           "TZ="                    unset   'Asia/Tokyo \n'
run "dot dot"                  "TZ="                    unset   '../etc/passwd\n'
run "dot dot inside"           "TZ="                    unset   'Asia/../Tokyo\n'
run "absolute path"            "TZ="                    unset   '/usr/share/zoneinfo/Asia/Tokyo\n'
run "colon form"               "TZ="                    unset   ':Asia/Tokyo\n'
run "shell characters"         "TZ="                    unset   'Asia/Tokyo;id\n'
run "CR at the end"            "TZ="                    unset   'Asia/Tokyo\r\n'
run "only the first line"      "TZ=set:Asia/Tokyo"      unset   'Asia/Tokyo\nEurope/Paris\n'

[ "$fail" = 0 ] && echo "ALL PASS" || echo "SOME FAILED"
exit "$fail"
