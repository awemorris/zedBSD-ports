#!/bin/sh
# zedBSD-ports: teach an autoconf tree the name zedBSD.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: autotools.sh WRKSRC
#
# Run before an autoconf configure (USES=configure with GNU_CONFIGURE=yes).
# An upstream tree carries its own copies of three things that do not know
# zedBSD, and each port would otherwise patch them one by one:
#
#   config.guess  prints nothing for uname -s zedBSD and fails;
#   config.sub    rejects the operating system zedbsd;
#   configure     (libtool's part) builds no shared library for a system
#                 it does not name (dynamic_linker=no).
#
# config.guess and config.sub are kept as *.zports-orig and replaced by
# short scripts that answer for zedBSD and hand anything else to the
# original.  In configure, a zedbsd* case is put before each of libtool's
# netbsd* cases of the library naming: zedBSD loads ELF shared objects by
# their SONAME (lib.so.MAJOR with a lib.so link), as Linux does.  Done
# once: a tree already done is left as it is.
set -eu
wrksrc=$1

find "$wrksrc" -name config.guess -type f | while read -r guess; do
	[ -e "$guess.zports-orig" ] && continue
	mv "$guess" "$guess.zports-orig"
	cat > "$guess" <<'EOF'
#!/bin/sh
# zedBSD-ports (Mk/scripts/autotools.sh): zedBSD, or the original.
if [ "$(uname -s 2>/dev/null)" = zedBSD ]; then
	echo "$(uname -m)-unknown-zedbsd"
	exit 0
fi
exec sh "$0.zports-orig" "$@"
EOF
	chmod +x "$guess"
done

find "$wrksrc" -name config.sub -type f | while read -r sub; do
	[ -e "$sub.zports-orig" ] && continue
	mv "$sub" "$sub.zports-orig"
	cat > "$sub" <<'EOF'
#!/bin/sh
# zedBSD-ports (Mk/scripts/autotools.sh): zedBSD, or the original.
case ${1:-} in
*-zedbsd*)
	cpu=${1%%-*}
	case $cpu in amd64) cpu=x86_64 ;; arm64) cpu=aarch64 ;; esac
	echo "$cpu-unknown-zedbsd"
	exit 0 ;;
esac
exec sh "$0.zports-orig" "$@"
EOF
	chmod +x "$sub"
done

find "$wrksrc" -name configure -type f | while read -r configure; do
	grep -q '^netbsd\*)$' "$configure" || continue
	grep -q '^zedbsd\*)$' "$configure" && continue
	awk '
		previous == "netbsd*)" && $0 ~ /^  version_type=/ {
			print "zedbsd*)"
			print "  version_type=linux"
			print "  need_lib_prefix=no"
			print "  need_version=no"
			print "  library_names_spec='\''$libname$release$shared_ext$versuffix $libname$release$shared_ext$major $libname$shared_ext'\''"
			print "  soname_spec='\''$libname$release$shared_ext$major'\''"
			print "  shlibpath_var=LD_LIBRARY_PATH"
			print "  shlibpath_overrides_runpath=no"
			print "  dynamic_linker='\''zedBSD ld.so'\''"
			print "  ;;"
			print ""
		}
		NR > 1 { print previous }
		{ previous = $0 }
		END { if (NR > 0) print previous }
	' "$configure" > "$configure.zports-tmp"
	cat "$configure.zports-tmp" > "$configure"
	rm -f "$configure.zports-tmp"
	echo "===> libtool in ${configure#"$wrksrc"/} knows zedbsd"
done
