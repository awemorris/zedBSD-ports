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
 * major, minor and makedev, when ZEDBSD_COMPAT_DEVNUM is defined: zedBSD has
 * none of the three.  The split is the one of Linux; it is only for a port
 * that copies device numbers around without making sense of them.
 */
#ifdef ZEDBSD_COMPAT_DEVNUM
#ifndef major
#define major(x)        ((unsigned int)((((x) >> 8) & 0xfff) | (((x) >> 32) & ~0xfffULL)))
#define minor(x)        ((unsigned int)(((x) & 0xff) | (((x) >> 12) & ~0xffULL)))
#define makedev(ma, mi) ((dev_t)((((unsigned long long)(ma) & 0xfffULL) << 8) | ((unsigned long long)(mi) & 0xffULL) | (((unsigned long long)(mi) & ~0xffULL) << 12) | (((unsigned long long)(ma) & ~0xfffULL) << 32)))
#endif
#endif

#endif
