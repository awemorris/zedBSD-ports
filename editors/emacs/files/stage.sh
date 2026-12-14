#!/bin/sh
# zedBSD-ports: editors/emacs: the install into the stage.
# Copyright (C) 2026 Awe Morris; SPDX-License-Identifier: Zlib
#
# usage: stage.sh native|cross WRKSRC HOSTDIR MAKE STAGEDIR PREFIX VERSION STRIP UNSTRIPPED LIBDIR
#
# The files that do not depend on the machine (Lisp, data) and the helper
# programs of lib-src are installed by the upstream rules; the emacs program
# itself is copied (it has no dump file here) as emacs-VERSION with a link
# emacs.  The program is saved in UNSTRIPPED before it is stripped; that copy
# is not in the stage.
set -eu
mode=$1 wrksrc=$2 hostdir=$3 make=$4 stagedir=$5 prefix=$6 version=$7 strip=$8
unstripped=$9 libdir=${10}

unset MAKEFLAGS MFLAGS MAKELEVEL MAKEOVERRIDES || true

# The strip of the zedBSD base system (a native build) takes no options.
strip_file() {
	if [ "$mode" = cross ]; then
		"$strip" --strip-unneeded "$1"
	else
		"$strip" "$1"
	fi
}

cd "$wrksrc"
if [ "$mode" = cross ]; then
	emacs="EMACS=$hostdir/src/emacs"
else
	emacs="EMACS=$wrksrc/src/emacs"
fi
flags="LIBS_TERMCAP=-lcurses LDFLAGS=-L$libdir"
# shellcheck disable=SC2086
"$make" install-arch-indep DESTDIR="$stagedir" $flags "$emacs"
# shellcheck disable=SC2086
"$make" -C lib-src install DESTDIR="$stagedir" $flags

for f in "$stagedir$prefix"/libexec/emacs/"$version"/*/hexl \
	"$stagedir$prefix"/libexec/emacs/"$version"/*/movemail; do
	[ ! -f "$f" ] || strip_file "$f"
done

mkdir -p "$stagedir$prefix/bin"
cp -f src/emacs "$unstripped"
cp -f src/emacs "$stagedir$prefix/bin/emacs-$version"
strip_file "$stagedir$prefix/bin/emacs-$version"
chmod 755 "$stagedir$prefix/bin/emacs-$version"
ln -sf "emacs-$version" "$stagedir$prefix/bin/emacs"
