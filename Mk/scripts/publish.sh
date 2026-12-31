#!/bin/sh
# zedBSD-ports: build the ports that changed since the last publish, cross
# for zedBSD, and upload their packages.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: publish.sh      (run by `make publish` in the top directory; every
#                         input is an environment variable)
#
# This runs on the host that builds the packages (Linux with GNU make, the
# zedBSD tree's cross toolchain and the credentials of the bucket); nothing
# on zedBSD runs it.  It publishes: `make upload` puts the packages in the
# release bucket.
#
# What it does:
#
#   1. The cross environment file is $ZEDBSD_CROSS_ENV, by default
#      $ZEDBSD_TREE/build/$ZEDBSD_PLATFORM/cross/environment.sh, which the
#      zedBSD tree writes with `make PLATFORM=<platform> cross-env`.  It must
#      exist; the script does not make it.  ARCH (x86_64, aarch64 or
#      riscv64; the directory of packages/) is the cpu of the triple in that
#      file, and when ARCH is given it must agree.  Without ZEDBSD_CROSS_ENV
#      and ZEDBSD_PLATFORM, ARCH defaults to x86_64 and the platform to
#      x86_64; for another ARCH ZEDBSD_PLATFORM is required.
#
#   2. The ports to publish are chosen from the commit that was published
#      last ($PORTSDIR/.published-ARCH, a file of one SHA that git does not
#      keep) and HEAD: a port whose directory (GENRE/NAME/) has a changed
#      file, or every port when the top Makefile or a file of Mk/ changed
#      (Mk/scripts/publish.sh itself does not count).  Without that file, or
#      when its commit is not in the history, every port.  attic/ and a
#      directory that is no longer a port are ignored.
#
#   3. A port that cannot be built for ARCH in a cross build (CROSS_BUILD=no,
#      or ONLY_FOR_ARCHS / NOT_FOR_ARCHS not matching: the port's own
#      check-arch and check-cross) is skipped.
#
#   4. The ports are put in an order in which a port comes after the ports
#      of the selection that its BUILD_DEPENDS, LIB_DEPENDS and RUN_DEPENDS
#      name.
#
#   5. For each port, `make package` and then `make upload`, both with
#      ZEDBSD_CROSS_ENV and ARCH.  The first failure stops the run: the state
#      file is not changed (a later run does the ports again; the packages
#      already made are kept, and an upload is repeatable).  The summary lists
#      what was done, what failed and what was skipped.
#
#   6. When every port succeeded, the state file becomes HEAD's SHA (written to
#      a temporary file and renamed).
#
# The environment:
#
#   PORTSDIR           the ports tree (set by the top Makefile)
#   ARCH               the architecture (see 1)
#   ZEDBSD_TREE        the zedBSD tree; needed unless ZEDBSD_CROSS_ENV names the file
#   ZEDBSD_PLATFORM    the platform of the tree's `make PLATFORM=` (see 1)
#   ZEDBSD_CROSS_ENV   the environment file (default: see 1)
#   PUBLISH_DRY_RUN    yes: print the ports that would be published, in
#                      order, and the ones skipped; build, upload and
#                      state are not touched
#   UPLOAD_DRY_RUN     yes: build the packages, but upload nothing (the
#                      credentials are not needed then)
#   INDEX_BASE_ABI     yes: the INDEX lines get the tenth field (base-abi),
#                      see Mk/scripts/upload.sh (default no)
#   R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY ...   read by make upload
#                      (Mk/scripts/upload.sh); put there by the caller, such
#                      as a cron job, never kept in this tree
#   MAKE               GNU make (default make)
set -eu

die() {
	echo "publish: $*" >&2
	exit 1
}

portsdir=${PORTSDIR:-}
[ -n "$portsdir" ] || die "PORTSDIR is not set (run make publish)"
make_cmd=${MAKE:-make}
arch=${ARCH:-}
tree=${ZEDBSD_TREE:-}
platform=${ZEDBSD_PLATFORM:-}
cross_env=${ZEDBSD_CROSS_ENV:-}
dry=${PUBLISH_DRY_RUN:-no}
upload_dry=${UPLOAD_DRY_RUN:-no}
index_base_abi=${INDEX_BASE_ABI:-no}

case $dry in yes|no) ;; *) die "PUBLISH_DRY_RUN is yes or no, not '$dry'" ;; esac

# 1. The environment file and ARCH.
if [ -z "$cross_env" ]; then
	[ -n "$tree" ] || die "set ZEDBSD_TREE to the zedBSD tree (on the command line or in local.mk)"
	if [ -z "$platform" ]; then
		case ${arch:-x86_64} in
		x86_64) platform=x86_64 ;;
		*) die "ARCH=$arch: set ZEDBSD_PLATFORM to the platform of the zedBSD tree (make PLATFORM=<platform> cross-env)" ;;
		esac
	fi
	cross_env=$tree/build/$platform/cross/environment.sh
fi
[ -f "$cross_env" ] || die "$cross_env: no such file; make it in the zedBSD tree with: make PLATFORM=${platform:-<platform>} toolchain-cached sysroot cross-env"

triple=$( set +u; . "$cross_env" >/dev/null 2>&1 || exit 1; printf '%s' "${ZEDBSD_CROSS_TRIPLE:-}" ) ||
	die "$cross_env: cannot read it"
case ${triple%%-*} in
x86_64) triple_arch=x86_64 ;;
aarch64) triple_arch=aarch64 ;;
riscv64) triple_arch=riscv64 ;;
*) die "$cross_env: ZEDBSD_CROSS_TRIPLE='$triple' is not a known target" ;;
esac
if [ -z "$arch" ]; then
	arch=$triple_arch
elif [ "$arch" != "$triple_arch" ]; then
	die "ARCH=$arch but $cross_env is for $triple_arch"
fi

if [ "$dry" = no ] && [ "$upload_dry" != yes ] &&
	{ [ -z "${R2_ACCESS_KEY_ID:-}" ] || [ -z "${R2_SECRET_ACCESS_KEY:-}" ]; }; then
	die "R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY are not in the environment (UPLOAD_DRY_RUN=yes uploads nothing)"
fi

# The make of one port: the cross environment and the architecture.
port_make() {
	_dir=$1
	shift
	"$make_cmd" -s --no-print-directory -C "$portsdir/$_dir" \
		ZEDBSD_CROSS_ENV="$cross_env" ARCH="$arch" UPLOAD_DRY_RUN="$upload_dry" \
		INDEX_BASE_ABI="$index_base_abi" "$@"
}

git_ports() {
	git -c core.quotepath=off -C "$portsdir" "$@"
}

head=$(git_ports rev-parse HEAD) || die "$portsdir is not a git tree"
state=$portsdir/.published-$arch
state_sha=
[ ! -f "$state" ] || state_sha=$(sed -n '1{s/[[:space:]]//g;p;}' "$state")

if [ "$dry" = no ] && ! git_ports diff --quiet HEAD; then
	die "the tree has uncommitted changes to tracked files; commit them first (the state records HEAD)"
fi

# 2. The ports, and which of them changed.
all=$("$make_cmd" -s --no-print-directory -C "$portsdir" list) || die "make list failed"
allflat=$(printf '%s\n' "$all" | tr '\n' ' ')

selected=
why=
if [ -z "$state_sha" ]; then
	selected=$all
	why="no earlier publish for $arch"
elif ! git_ports cat-file -e "$state_sha^{commit}" 2>/dev/null; then
	selected=$all
	why="$state_sha (the state of $arch) is not in the history"
elif [ "$state_sha" = "$head" ]; then
	why="already published at $head"
else
	changed=$(git_ports diff --name-only "$state_sha" "$head")
	everything=no
	chosen=
	while IFS= read -r path; do
		[ -n "$path" ] || continue
		case $path in
		Mk/scripts/publish.sh) ;;
		Makefile|Mk/*) everything=yes ;;
		attic/*) ;;
		*/*/*)
			genre=${path%%/*}
			rest=${path#*/}
			origin=$genre/${rest%%/*}
			case " $allflat " in
			*" $origin "*)
				case " $chosen " in *" $origin "*) ;; *) chosen="$chosen $origin" ;; esac
				;;
			esac
			;;
		esac
	done <<EOF
$changed
EOF
	if [ "$everything" = yes ]; then
		selected=$all
		why="Makefile or Mk/ changed since $state_sha"
	else
		for origin in $all; do
			case " $chosen " in *" $origin "*) selected="$selected$origin
" ;; esac
		done
		why="changed since $state_sha"
	fi
fi
selected=$(printf '%s' "$selected" | sed '/^$/d')

echo "publish: ARCH=$arch, $cross_env"
echo "publish: HEAD $head; $why"

# 3. The ports that cannot be built this way are skipped.
runnable=
skipped=
for origin in $selected; do
	if out=$(port_make "$origin" check-arch check-cross 2>&1); then
		runnable="$runnable $origin"
	else
		reason=$(printf '%s\n' "$out" | sed -n '/^make[:[]/d;p' | sed -n '1p')
		skipped="$skipped
$origin (${reason:-cannot be built for $arch})"
	fi
done
runnable=${runnable# }

# 4. Dependencies first: a port after the selected ports it depends on.
for origin in $runnable; do
	depline=$(port_make "$origin" show-depends) || die "$origin: show-depends failed"
	deps=
	for token in $(printf '%s\n' "$depline" | sed -n 's/^\(build\|lib\|run\): //p'); do
		dep=${token##*:}
		case " $runnable " in *" $dep "*) [ "$dep" = "$origin" ] || deps="$deps $dep" ;; esac
	done
	var=deps_$(printf '%s' "$origin" | tr -c 'A-Za-z0-9' _)
	eval "$var=\$deps"
done

ordered=
pending=$runnable
while [ -n "$pending" ]; do
	left=
	moved=no
	for origin in $pending; do
		var=deps_$(printf '%s' "$origin" | tr -c 'A-Za-z0-9' _)
		eval "deps=\$$var"
		ready=yes
		for dep in $deps; do
			case " $ordered " in *" $dep "*) ;; *) ready=no ;; esac
		done
		if [ "$ready" = yes ]; then
			ordered="$ordered $origin"
			moved=yes
		else
			left="$left $origin"
		fi
	done
	[ "$moved" = yes ] || die "the dependencies of$left form a cycle"
	pending=${left# }
done
ordered=${ordered# }

count=0
for origin in $ordered; do count=$((count + 1)); done
echo "publish: $count port(s), in this order:"
for origin in $ordered; do echo "  $origin"; done
if [ -n "$skipped" ]; then
	echo "publish: skipped:"
	printf '%s\n' "$skipped" | sed -n '/./s/^/  /p'
fi

if [ "$dry" = yes ]; then
	echo "publish: PUBLISH_DRY_RUN=yes: nothing built, uploaded or recorded"
	exit 0
fi

# 5. Package and upload each, and stop at the first failure.
done_list=
failed=
for origin in $ordered; do
	echo "publish: ===> $origin"
	if port_make "$origin" package && port_make "$origin" upload; then
		done_list="$done_list $origin"
	else
		failed=$origin
		break
	fi
done

echo "publish: summary"
echo "  done:${done_list:- (none)}"
echo "  failed: ${failed:-(none)}"
if [ -n "$skipped" ]; then
	echo "  skipped:"
	printf '%s\n' "$skipped" | sed -n '/./s/^/    /p'
else
	echo "  skipped: (none)"
fi
if [ -n "$failed" ]; then
	echo "publish: $failed failed; $state is not changed" >&2
	exit 1
fi

# 6. Everything is published up to HEAD.
printf '%s\n' "$head" > "$state.tmp"
mv "$state.tmp" "$state"
echo "publish: $state is now $head"
