# zedBSD-ports

The ports tree of zedBSD: the third-party software that is not part of the
base system.  A port is a directory `GENRE/NAME` (such as
`archivers/zlib`) holding a `Makefile`, a `distinfo` (the size and SHA-256
of each source archive), a `pkg-descr` and, when needed, `patches/` and
`files/`.

The tree is built on zedBSD itself, with the make of the base system
(`/bin/make`, see make(1)) and POSIX sh.  Everything installs under
`PREFIX` (default `/usr/local`).  A port whose upstream build needs GNU make
depends on `devel/gmake`.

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
