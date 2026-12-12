# zedBSD-ports

The ports tree of zedBSD: the third-party software that is not part of the
base system.  A port is a directory `GENRE/NAME` (such as
`archivers/zlib`) holding a `Makefile`, a `distinfo` (the size and SHA-256
of each source archive), a `pkg-descr` and, when needed, `patches/` and
`files/`.

The tree is built on zedBSD itself, with the make of the base system
(`/bin/make`, see make(1)) and POSIX sh.  Everything installs under
`PREFIX` (default `/usr/local`).  A port whose upstream build needs GNU make
depends on `devel/gmake`.  The ports can also be built on another system for
zedBSD (see Cross building, last).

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
`fetch-all`, `checksum-all`, `clean-all`.

## Packages and upload

`make package` writes `packages/ARCH/NAME-VERSION.tar.gz`: the stage and its
`+MANIFEST`, as a ustar archive compressed with `gzip -9` (the `GZIP`
setting).  `PACKAGES` moves the directory.

`make upload` makes the package and puts it in the release bucket under
`packages/ARCH/NAME-VERSION.tar.gz`, with `NAME-VERSION.tar.gz.sha256` (the
digest and the name, as `sha256sum` writes them) beside it.  It is done by
`Mk/scripts/upload.sh` with curl 7.75 or later (`--aws-sigv4`).

The environment:

| Variable | Meaning |
| --- | --- |
| `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | The credentials (required). |
| `R2_ENDPOINT` | The S3 endpoint of the account (default: the release account's). |
| `R2_BUCKET` | The bucket (default `zedbsd-releases`). |
| `R2_PUBLIC_URL` | Only used to print the URL the file will have. |
| `UPLOAD_TOOL` | `auto` (default), `curl` or `fetch`. |
| `UPLOAD_DRY_RUN` | `yes` prints what would be uploaded and runs no network command. |

The secret key is not put on a command line: it is written to a temporary
file readable only by its owner, which curl reads and which is removed when
the script ends.

Uploading to the real bucket publishes the package.  Try `make upload
UPLOAD_DRY_RUN=yes` first; to try the upload itself, point `R2_ENDPOINT` at
a server of your own.

A system other than the one a package was built for cannot use it: the
directory under `packages/` is the machine name (`uname -m`).

On zedBSD itself, `make upload` works if curl is installed.  The base
`fetch` cannot yet send a file (PUT), so without curl the upload stops with
a message; use a host that has curl, with the `packages/` directory copied
to it, and run `sh Mk/scripts/upload.sh FILE KEY "sha256sum" auto`.
On a system whose `cksum` has no `-a sha256` (a host), give `SHA256=sha256sum`.

## Cross building

A port can also be built on another system (the host: Linux with GNU make,
curl, tar, gzip and sha256sum) for zedBSD, with the toolchain that the zedBSD
tree makes for its own cross builds.  Nothing changes unless it is asked for:
without the variables below a port builds natively, as described above.

```
cd archivers/xz
make ZEDBSD_CROSS_ENV=/path/to/zedBSD/build/x86_64/packages/toolchain/environment.sh package
```

writes `packages/x86_64/xz-VERSION.tar.gz` from a work tree under
`work/x86_64/`.  The file `environment.sh` is the one the zedBSD tree writes in
`BUILD/packages/toolchain/`; the same variable may be in the environment or in
`local.mk`.  A cross build may also be selected by `ZEDBSD_CROSS_TRIPLE`
alone in the environment (as the file leaves it when sourced, with the
compilers `CC` and `CXX` and the rest of its names); nothing is read then.
Everything goes through the host's GNU make: `make` must be GNU make, and the
base make of zedBSD does not read `Mk/host.mk`.

| Variable | Meaning |
| --- | --- |
| `ZEDBSD_CROSS_ENV` | The environment file, read by the shell (`.`): `CC CXX LD AR RANLIB NM OBJCOPY OBJDUMP STRIP READELF` and `ZEDBSD_CROSS_TRIPLE ZEDBSD_CROSS_SYSROOT ZEDBSD_CROSS_CMAKE_TOOLCHAIN ZEDBSD_CROSS_AUTOCONF_CACHE`.  A name given on the make command line wins over the file. |
| `ZEDBSD_CROSS_TRIPLE` | `x86_64-unknown-zedbsd`, `aarch64-...` or `riscv64-...`: the target, and `ARCH` (`x86_64`, `arm64`, `riscv64`; the directory of `packages/`) from its first word. |
| `CROSS_DEPENDS_ROOT` | Where the libraries a port needs for zedBSD are installed (default `WRKDIRPREFIX/ARCH/localbase`; the files are under `LOCALBASE` in it). |
| `CC_FOR_BUILD` | The host's compiler (default `cc`), for a port that builds a tool for itself. |
| `CROSS_BUILD` | In a port's Makefile: `yes` (default), `no` (the build runs the programs it makes: a cross build stops with `ORIGIN: not cross-buildable; build it natively`) or `only` (a native build stops with `ORIGIN: cross build only`). |

What differs from a native build:

- The compilers and binutils are the file's (`zedbsd-clang`, `zedbsd-ar`,
  and so on, which carry the target and the sysroot).  `FETCH` is
  `curl -fsSL`, `PAX` is `Mk/scripts/hostpax.sh` (the part of pax(1) the
  framework uses, over `tar --format=ustar`; the files are owned by root, in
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
