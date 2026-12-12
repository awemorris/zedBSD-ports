# zedBSD-ports
# Copyright (C) 2026 Awe Morris
#
# SPDX-License-Identifier: Zlib

# USES=cxx: the port is C++, so it needs the LLVM C++ library (devel/libcxx:
# libc++, libc++abi and libunwind).
#
# On zedBSD the configuration file that lang/clang installs for clang++ already
# finds the C++ headers and links the library, so only the dependency is added.
#
# In a cross build the driver of the cross toolchain does not do that.  The
# library is in CROSS_DEPENDS_ROOT (the build is given -L and -Wl,-rpath-link
# there already), so the C++ headers are put on the include path and the three
# libraries are named for every link, in LDFLAGS (which autoconf and CMake both
# take into every link, their tests of the compiler too; the linker does not
# care about the order of shared libraries).  CXXFLAGS (CFLAGS, and the headers)
# is passed to the build, which a port without USES=cxx is not given.
LIB_DEPENDS += lib/libc++.so.1:devel/libcxx
ifdef ZPORTS_CROSS
ZPORTS_CXX := yes
CXXFLAGS ?= $(CFLAGS)
CXXFLAGS += -isystem $(ZPORTS_DEPSBASE)/include/c++/v1
LDFLAGS += -lc++ -lc++abi -lunwind
endif
