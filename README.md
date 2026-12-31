# zedBSD-ports

The ports tree of zedBSD: the third-party software that is not part of the
base system.  A port is a directory `GENRE/NAME` (such as
`archivers/zlib`) holding a `Makefile`, a `distinfo` (the size and SHA-256
of each source archive), a `pkg-descr` and, when needed, `patches/` and
`files/`.

The tree is built on zedBSD itself, with the make of the base system
(`/usr/bin/make`, see make(1)) and POSIX sh.  Everything installs under
`PREFIX` (default `/usr/local`).  A port whose upstream build needs GNU make
depends on `devel/gmake`.  The ports can also be built on another system for
zedBSD (see Cross building, last).

The base system has no compiler.  Install one before building on zedBSD:

```
su -c 'sysinst install clang'   # or: sudo sysinst install clang
```

This installs `lang/clang` (`cc`, `c++`, `clang`, `clang++`, `ld`) and its
C++ library `devel/libcxx` under `/usr/local`; the C headers, the C start
files and the compiler runtime library come with the base system's
development files (`/usr/include`, `/usr/lib`).

The settings every port shares are at the top of `Makefile`; override them
on the command line (`make PREFIX=/opt`), in the environment, or in
`local.mk` beside it (not kept in git).  The rules are in `Mk/port.mk`, the
steps in `Mk/scripts/`.

## Using it

```
cd archivers/zlib
make                 # fetch, checksum, extract, patch, configure, build, stage
su -c 'make install' # or: sudo make install
```

Everything up to the stage runs as an ordinary user; `install` and
`uninstall` write the running system and run as root.

The targets of a port: `fetch checksum extract patch configure build stage
install uninstall (deinstall) reinstall package upload clean distclean
describe depends`.  `make` with no target goes up to `stage`.

The targets of the whole tree, run in the top directory: `list`, `index`,
`fetch-all`, `checksum-all`, `clean-all`, and `publish` (see Publishing, last).

## What a port says it uses

`USES` names the method of the port's upstream build (`Mk/uses/NAME.mk`):

| Value | Meaning |
| --- | --- |
| `configure` | A `configure` script; with `GNU_CONFIGURE=yes` the options every autoconf script takes, and the name zedBSD taught to its `config.guess`, `config.sub` and libtool.  libtool is also given `lt_cv_deplibs_check_method=pass_all` (`CONFIGURE_ENV`): it cannot check a library on a system it does not know, and with its answer there ("unknown") it builds no shared library for a library linked with `-no-undefined` and leaves a library's own dependencies out of its `NEEDED` entries.  A port does not set it itself. |
| `gmake` | The upstream Makefiles need GNU make (`devel/gmake`). |
| `cmake`, `meson` | CMake or Meson (with Ninja) configures in `WRKDIR/build`. |
| `cxx` | The port is C++.  It depends on the C++ library, `lib/libc++.so.1` of `devel/libcxx`.  On zedBSD that is all: the configuration file of `clang++` that `lang/clang` installs finds the headers and links the library.  In a cross build the driver of the cross toolchain does not, so the C++ headers (`-isystem CROSS_DEPENDS_ROOT/PREFIX/include/c++/v1`) are added to `CXXFLAGS` (which is `CFLAGS` and that, and is passed to the build only for such a port) and `-lc++ -lc++abi -lunwind` to `LDFLAGS`; the directory of the library is on the build's `-L` and `-Wl,-rpath-link` already.  A port does not write them itself. |

## Packages and upload

`make package` writes `packages/ARCH/NAME-VERSION.tar.gz`: a ustar archive
compressed with `gzip -9` (the `GZIP` setting) whose first two members are
`+META` and `+MANIFEST` (a reader takes the description from the start of
the file), followed by the stage's files under `PREFIX`.  `PACKAGES` moves
the directory.

The package is a file target of the stage: `make package` and `make upload`
do not make it again while it is newer than the stage cookie (a new `make
stage`, or `make clean`, makes a new one).  The same stage gives the same
bytes: every member's time is `SOURCE_DATE_EPOCH` (the time of every file in
the stage is set to it just before archiving, which nothing in the install
reads back), gzip runs with `-n`, the owner is root (numeric, with
the names root and wheel) and the members are in name order, `+META` and
`+MANIFEST` first.  `package.sh` pipes the sorted names to `pax -w -d -x ustar
-o uid=0 -o gid=0 -o uname=root -o gname=wheel`, which the base system's `pax`
and `Mk/scripts/hostpax.sh` (the host's tar, in a cross build) both take; a
base `pax` without `-d` and `-o` is found out by a trial write, and is given
the top-level names instead, so a package it makes carries the builder's owner
and the file system's directory order.  The stage is made under `umask 022`,
so the modes of its directories do not depend on the builder's umask.  The two
writers differ only in that GNU tar writes a trailing `/` on a directory's
name and `pax` does not.

`SOURCE_DATE_EPOCH` is, in this order: the variable in the environment or on
the command line; else the modification time of the newest regular file of the
extracted source, which `Mk/scripts/epoch.sh` reads right after the extraction
(before the patches, whose files are new) and keeps in `WRKDIR/.source-date-epoch`
(`extract.sh` puts back the times the archive holds, so the number is the same
on every build of the same archive); else 1, for a port that has no source
archive.  The times are read with `stat -c %Y`, through `find -exec ... +`,
which the base system's tools and the host's both take.  The members of a
package of `archivers/zlib` therefore have the time of its newest source
file, and a second build of it is byte for byte the same.

`+META` is a list of `key=value` lines (`Mk/scripts/meta.sh`):

```
name=zlib
version=1.3.2
origin=archivers/zlib
arch=x86_64
abi=zedbsd:1
base-abi=2
prefix=/usr/local
comment=Lossless data-compression library
www=https://zlib.net/
license=Zlib
depends=
flatsize=26
```

`version` is `DISTVERSION`, then `_REVISION` when `PORTREVISION` is not 0.
`abi` is `zedbsd:` and the major number of the release (`uname -r`); the
`ABI` setting overrides it.  In a cross build it is the target's release,
not the host's (see Cross building).  `base-abi` is the base ABI version of
the system the package was built against: the value of `KERN_ABI_VERSION` in
`uapi/abi.h` (or, in a sysroot that defines it there, `sys/abi.h`) under
`usr/include` of the build's sysroot (`ZEDBSD_CROSS_SYSROOT` in a cross
build, `/` in a native one; `BASE_ABI_INCLUDE` overrides the include
directory).  It
is a positive integer that the base raises when it changes an interface a
built program can need.  The key is left out when neither file exists,
and the build stops when the file holds no positive integer.  `pkg` refuses
to install a package whose `base-abi` is greater than the base's own, unless
it is forced with `-f`; a package without the key is accepted.  `depends` holds the names of the ports in
`LIB_DEPENDS` and `RUN_DEPENDS`, separated by spaces (each port is asked its
name with `make show-portname`).  `flatsize` is the bytes of the regular
files under `PREFIX`.  `+MANIFEST` lists the files with their modes and
SHA-256 digests.  A value does not contain a newline.

`make stage` also creates `PREFIX/share/licenses/NAME/+LICENSE` (see
`licenses(5)`), even when `LICENSE_FILE` is empty, with `name`, `version`
(`DISTVERSION`, without `_REVISION`), `license`, optional `www`, and `files`
(the basenames copied from `LICENSE_FILE`), so the license index is
included in the package.  `LICENSE` must be an SPDX license expression (for
example `0BSD AND GPL-2.0-or-later`, or `LicenseRef-NAME` when not on the
SPDX list).  Packages that have already been published are not rebuilt for
this index; they pick it up the next time they are updated.

## The records of what is installed

`make install` writes a record for each port in `PKG_DBDIR` (default
`/var/pkg/db`, under `DESTDIR`), in the directory `NAME`:

| File | Contents |
| --- | --- |
| `+META` | The package's `+META`. |
| `+MANIFEST` | The files installed, with their modes and SHA-256 digests. |
| `+DIRS` | The directories the install created; uninstall removes them when they are empty. |
| `+SOURCE` | `ports:ORIGIN`. |
| `+DEPENDS` | The names of the packages it needs, one per line. |

`make uninstall` refuses while another record's `+DEPENDS` names this port,
and leaves a file whose digest changed since the install.  The old record
directory `/var/db/zports` is neither read nor written.

`make upload` makes the package and puts it in the release bucket under
`packages/ARCH/NAME-VERSION.tar.gz`, with `NAME-VERSION.tar.gz.sha256` (the
digest and the name, as `sha256sum` writes them) beside it, and then updates
the package index of that architecture (see "The index" below).  It is done by
`Mk/scripts/upload.sh`, with curl 7.75 or later (`--aws-sigv4`) or, on zedBSD,
the base system's `fetch` (`-T` sends the file, `-A s3` signs the request,
`-H` adds a request header and `-D` keeps the response head; `auto` uses it
only when its usage names all of them).

The environment:

| Variable | Meaning |
| --- | --- |
| `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | The credentials (required). |
| `R2_ENDPOINT` | The S3 endpoint of the account (default: the release account's). |
| `R2_BUCKET` | The bucket (default `zedbsd-releases`). |
| `R2_PUBLIC_URL` | Only used to print the URL the file will have. |
| `UPLOAD_TOOL` | `auto` (default), `curl` or `fetch`.  `auto` uses the base `fetch` on zedBSD when it can send a file, and curl otherwise. |
| `FETCH` | The `fetch` command (default `fetch`), for the `fetch` tool. |
| `UPLOAD_DRY_RUN` | `yes` prints what would be uploaded and runs no network command. |
| `INDEX_BASE_ABI` | `yes` adds the tenth field to the index line (see The index); default `no`. |

The secret key is not put on a command line.  For curl it is written to a
temporary file readable only by its owner, which curl reads and which is
removed when the script ends.  For `fetch` it is set as `AWS_SECRET_ACCESS_KEY`
(with `AWS_ACCESS_KEY_ID`) in the environment of that one process, which is
where `fetch` reads it.

Uploading to the real bucket publishes the package.  Try `make upload
UPLOAD_DRY_RUN=yes` first; to try the upload itself, point `R2_ENDPOINT` at
a server of your own.

### The index

`packages/ARCH/INDEX` in the bucket lists the packages of an architecture, so
that a reader needs no listing of the bucket (a listing needs a signature).
It is a text file with one line per package, sorted by name:

```
name|version|origin|comment|depends|file|size|sha256|abi
xz|5.4.1|archivers/xz|LZMA compression tools|zlib|xz-5.4.1.tar.gz|152340|615a89e7369aacb8b278e848f675e7fc4d1eb18111f265ade5b7228775a0dd9c|zedbsd:1
zlib|1.3.2|archivers/zlib|Lossless data-compression library||zlib-1.3.2.tar.gz|10841|2dfdea5c3b063a3edbfe7568c5d938e1061566170f1365339062bebad64638f8|zedbsd:1
```

The fields come from `+META` (`name`, `version`, `origin`, `comment`,
`depends`, `abi`) and from the package file (`file`, its `size` in bytes and
its `sha256`).  A `|` in the comment is written as `/`.  There is exactly one
line for a name: an upload of a new version replaces the old line, and the
old package file stays in the bucket.

After the package and its `.sha256` are put, `make upload`:

1. reads `INDEX` with a signed GET and keeps its `ETag` (status 404 means the
   index does not exist yet);
2. replaces or adds the line of this package;
3. puts the new `INDEX` back with `If-Match: <ETag>`, or with `If-None-Match:
   *` when there was none, so that it replaces only the index it read and the
   first upload creates it;
4. if the store answers 412 (Precondition Failed), somebody else changed the
   index in between, and it starts again from 1, up to 5 times.

When the 5 tries are used up, `make upload` fails with a message; the package
itself is already uploaded, and running `make upload` again fixes the index.
Two uploads at the same time therefore both end up in the index.  There is no
checksum file for `INDEX`: it is read over TLS, and the line holds the
package's SHA-256.  `UPLOAD_DRY_RUN=yes` prints the line without any network
command.

With `INDEX_BASE_ABI=yes` the line has a tenth field, `base-abi`, the value of
the `base-abi` key of `+META` (empty when `+META` has none):

```
name|version|origin|comment|depends|file|size|sha256|abi|base-abi
```

It lets `pkg` refuse a package that needs a newer base before it downloads
the file.  The default is `no`, and a line then has exactly nine fields.
Switch it on only after a zedBSD release whose `pkg` accepts an `INDEX` line of
more than nine fields is out and the systems that matter have upgraded to it:
a `pkg` of an older release requires exactly nine fields, and it refuses the
whole `INDEX` at the first line of ten.  The lines of other packages are kept
as they are when a line is replaced or added, so an `INDEX` that has lines of
nine and of ten fields is fine for the newer `pkg`; the ten-field lines appear
as packages are uploaded again.

A system other than the one a package was built for cannot use it: the
directory under `packages/` is the machine name (`uname -m`).

On zedBSD itself, `make upload` uses the base `fetch`, so nothing needs to be
installed.  The signature carries the time of the request: if the system's
clock is more than a few minutes off, the store refuses it with status 403.
On a system whose `cksum` has no `-a sha256` (a host), give `SHA256=sha256sum`.

## Cross building

A port can also be built on another system (the host: Linux with GNU make,
curl, tar, gzip and sha256sum) for zedBSD, with the toolchain that the zedBSD
tree makes for its own cross builds.  Nothing changes unless it is asked for:
without the variables below a port builds natively, as described above.

In the zedBSD tree, `make PLATFORM=x86_64 cross-env` writes the environment
file (and the wrappers, the CMake and Meson files it names) in
`build/x86_64/cross/`; the toolchain (`make PLATFORM=x86_64 toolchain-cached`)
and the sysroot (`make PLATFORM=x86_64 sysroot`) are made first, as needed
(`cross-env` itself needs the sysroot).  Then, in the ports:

```
cd archivers/xz
make ZEDBSD_CROSS_ENV=<zedBSD tree>/build/x86_64/cross/environment.sh package
```

writes `packages/x86_64/xz-VERSION.tar.gz` from a work tree under
`work/x86_64/`.  The file `environment.sh` is the one the zedBSD tree writes in
`build/<platform>/cross/` (older trees wrote it in
`build/<platform>/packages/toolchain/`); the same variable may be in the
environment or in `local.mk`.  A cross build may also be selected by `ZEDBSD_CROSS_TRIPLE`
alone in the environment (as the file leaves it when sourced, with the
compilers `CC` and `CXX` and the rest of its names); nothing is read then.
Everything goes through the host's GNU make: `make` must be GNU make, and the
base make of zedBSD does not read `Mk/host.mk`.

| Variable | Meaning |
| --- | --- |
| `ZEDBSD_CROSS_ENV` | The environment file, read by the shell (`.`): `CC CXX LD AR RANLIB NM OBJCOPY OBJDUMP STRIP READELF` and `ZEDBSD_CROSS_TRIPLE ZEDBSD_CROSS_SYSROOT ZEDBSD_CROSS_CMAKE_TOOLCHAIN ZEDBSD_CROSS_AUTOCONF_CACHE`.  A name given on the make command line wins over the file. |
| `ZEDBSD_CROSS_TRIPLE` | `x86_64-unknown-zedbsd`, `aarch64-...` or `riscv64-...`: the target, and `ARCH` (`x86_64`, `aarch64`, `riscv64`, as `uname -m` prints on the target; the directory of `packages/`) from its first word. |
| `CROSS_DEPENDS_ROOT` | Where the libraries a port needs for zedBSD are installed (default `WRKDIRPREFIX/ARCH/localbase`; the files are under `LOCALBASE` in it). |
| `ABI` | What a package says it was built for (`abi` in `+META`, and in the INDEX).  In a cross build the default is `zedbsd:` and the major number of the target's release (the `VERSION` of the zedBSD tree's top Makefile, the tree being the path before `/build/` in `ZEDBSD_CROSS_SYSROOT`), not of the host's `uname -r`; if the tree cannot be found the build stops and asks for `ABI=zedbsd:N`. |
| `CC_FOR_BUILD` | The host's compiler (default `cc`), for a port that builds a tool for itself. |
| `CROSS_BUILD` | In a port's Makefile: `yes` (default), `no` (the build runs the programs it makes: a cross build stops with `ORIGIN: not cross-buildable; build it natively`) or `only` (a native build stops with `ORIGIN: cross build only`). |

What differs from a native build:

- The compilers and binutils are the file's (`zedbsd-clang`, `zedbsd-ar`,
  and so on, which carry the target and the sysroot).  `FETCH` is
  `curl -fsSL`, `PAX` is `Mk/scripts/hostpax.sh` (the part of pax(1) the
  framework uses, over `tar --format=ustar`, including `-d` and `-o uid=`,
  `gid=`, `uname=`, `gname=`; by default the files are owned by root, in
  name order), `SHA256` is `sha256sum` and `GZIP` is `gzip`.  Any of them
  can be set on the command line.
- `GNU_CONFIGURE=yes` adds `--host=TRIPLE` and `--build=` (the tree's own
  `config.guess`, else `cc -dumpmachine`), and `ZEDBSD_CROSS_AUTOCONF_CACHE`
  is read as `CONFIG_SITE`.  `USES=cmake` adds `-DCMAKE_TOOLCHAIN_FILE=` (a
  small file that includes `ZEDBSD_CROSS_CMAKE_TOOLCHAIN` and lets cmake look
  in `CROSS_DEPENDS_ROOT`).  `USES=meson` has no cross build yet.
- The programs a port builds with (a `BUILD_DEPENDS` or `EXTRACT_DEPENDS` file
  in a `bin` or `sbin` directory: `gmake`, `cmake`, `ninja`, `pkgconf`,
  `xz`, `bzip2`...) are the host's, found on `PATH` (`gmake` is the host's
  `gmake`, or its `make` when that is GNU make).  A missing one stops the build
  with a message; no port is built or installed for the host, so install it
  with the host's package manager.
- Every other dependency (`LIB_DEPENDS`, and the build dependencies that are
  not programs) is a library for zedBSD: its port is cross-built the same way
  and installed with `DESTDIR=$CROSS_DEPENDS_ROOT`.  The build is given `-I`,
  `-L` and `-Wl,-rpath-link` there, `PKG_CONFIG_LIBDIR` and
  `PKG_CONFIG_SYSROOT_DIR` for pkg-config (and the host's `PKG_CONFIG_PATH` is
  emptied), while the run-time search path stays `PREFIX/lib`.  The sysroot of
  the zedBSD tree is not written.  Remove that directory to rebuild them
  (`make clean` leaves it, since ports share it).
- `make install` and `make uninstall` need a `DESTDIR` (they stop without
  one: the host is not written); `install` also installs `LIB_DEPENDS` and
  `RUN_DEPENDS` there.  `make upload` is the host's curl, as above.

A cross build never runs a program it made (it is for zedBSD and cannot run on the host); a
port whose build has to says `CROSS_BUILD=no` in its Makefile.

## Publishing

`make publish` builds the ports that changed and puts their packages in the
release bucket.  It is for the private build host (Linux with GNU make and a
zedBSD tree that has made its cross environment, see Cross building), not for
zedBSD itself and not for a contributor's checkout: it publishes.  It is
`Mk/scripts/publish.sh`, which says in its header what it does in detail.

```
cd $HOME/zedBSD-ports
make publish ARCH=x86_64 ZEDBSD_TREE=$HOME/zedBSD
```

- The environment file is `$(ZEDBSD_TREE)/build/<platform>/cross/environment.sh`
  (`ZEDBSD_TREE` has no default: give it on the command line, or once in
  `local.mk`; `ZEDBSD_PLATFORM` defaults to
  `x86_64` for `ARCH=x86_64` and must be given for another `ARCH`).
  `ZEDBSD_CROSS_ENV` names another file.  The script does not make it: it stops
  and says to run `make PLATFORM=<platform> toolchain-cached sysroot cross-env`
  in the zedBSD tree.  `ARCH` must be the cpu of the file's triple.
- The commit published last for an `ARCH` is in `.published-ARCH` here (not in
  git).  The ports that changed are those with a changed file in
  `GENRE/NAME/` between that commit and `HEAD`, or all of them when the top
  `Makefile` or a file of `Mk/` changed; with no such file, all of them.
  `attic/` and a port that was removed are ignored.  A port that cannot be
  cross built for `ARCH` (`CROSS_BUILD=no`, `ONLY_FOR_ARCHS`, `NOT_FOR_ARCHS`)
  is skipped.  A tree with uncommitted changes to tracked files is refused.
- A port comes after the selected ports in its `BUILD_DEPENDS`,
  `LIB_DEPENDS` and `RUN_DEPENDS`.  For each, `make package` then `make
  upload`.  The first failure stops the run and leaves `.published-ARCH` as it
  was (a later run does the same ports again; a package already made is kept
  and an upload is repeatable).  A summary lists the ports done, the failed one
  and the skipped ones.  When all succeed, `.published-ARCH` becomes `HEAD`.
- `PUBLISH_DRY_RUN=yes` prints the ports and their order, and the ones skipped,
  and builds nothing.  `UPLOAD_DRY_RUN=yes` builds the packages and uploads
  nothing (no credentials needed).

The credentials are the environment variables of `make upload`
(`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, and `R2_ENDPOINT` and
`R2_BUCKET` if they differ from the defaults).  They come from the
environment of the caller and are never kept in this tree.  A cron job on the
build host can read them from a file that only the user running the job can
read (the administrator makes it, mode 600, with `export R2_ACCESS_KEY_ID=...`
lines; this tree does not contain or create it).  In that user's crontab:

```
17 3 * * * . /etc/zedbsd-ports-publish.env && cd "$HOME/zedBSD-ports" && make publish ARCH=x86_64 ZEDBSD_TREE="$HOME/zedBSD" >> "$HOME/zedbsd-ports-publish.log" 2>&1
```

The zedBSD tree's cross environment is not made by `make publish`: the build
host keeps it current (the tree, `toolchain-cached`, `sysroot`, `cross-env`)
before the job runs.
