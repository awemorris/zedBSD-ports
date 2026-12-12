# attic

These are the recipes of the zedBSD tree's former cross-built collection of
third-party libraries and programs (the tree's `userland/other`), kept here as
references for writing ports.

The ports framework does not build them: each directory is the recipe as it
was (a Makefile for the tree's own build system, with its patches and files),
not a port.  The top Makefile leaves `attic/` out of the list of ports.  When a
port is written from one of them, the port goes to its genre (for example
`devel/`, `www/`), and the attic copy may stay or go.

The license files and notes that sat in a recipe's directory are kept in it.
