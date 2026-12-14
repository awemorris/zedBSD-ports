/*
 * zedBSD-ports: types and names that <sys/types.h> and friends of zedBSD do
 * not give, which BSD and Linux software takes for granted.  A port that
 * needs them adds -include $(PORTSDIR)/Mk/files/zedbsd-compat.h to its
 * flags.  Typedefs the same as the system's are harmless.
 */
#ifndef ZEDBSD_PORTS_COMPAT_H
#define ZEDBSD_PORTS_COMPAT_H

#include <sys/types.h>

typedef unsigned char   u_char;
typedef unsigned short  u_short;
typedef unsigned int    u_int;
typedef unsigned long   u_long;


/*
 * major, minor and makedev, when ZEDBSD_COMPAT_DEVNUM is defined (until the
 * system's own, BUG-752, is on the machine).  zedBSD's dev_t is 32 bits: the
 * class (major) in the upper 16 and the unit (minor) in the lower 16.
 */
#ifdef ZEDBSD_COMPAT_DEVNUM
#ifndef major
#define major(d)        ((unsigned int)(((d) >> 16) & 0xffff))
#define minor(d)        ((unsigned int)((d) & 0xffff))
#define makedev(ma, mi) ((dev_t)((((unsigned int)(ma) & 0xffff) << 16) | ((unsigned int)(mi) & 0xffff)))
#endif
#endif

#endif
