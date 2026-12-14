#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdarg.h>
#include <string.h>
#include <errno.h>
#include <sys/ioctl.h>

/* Gate STH2 Store open until controller signals RPMB readiness.
 * Prevents format-without-RPMB (res 32 / mount fail → ephemeral Store). */
#define STH2_GATE "/cache/tokyopro_sth2_go"
#define STH2_GATE_ALT "/tmp/tokyopro_sth2_go"
#define STH2_GATE_MAX_POLLS 75 /* 75 * 200ms = 15s */

static int is_store_path(const char *p) {
  return p && strstr(p, "Store_1.tf");
}

static int gate_present(void) {
  return access(STH2_GATE, F_OK) == 0 || access(STH2_GATE_ALT, F_OK) == 0;
}

static void wait_sth2_gate(const char *p) {
  int i;
  if (!is_store_path(p)) return;
  dprintf(2, "OPENLOG STH2_GATE wait (%s)\n", p);
  for (i = 0; i < STH2_GATE_MAX_POLLS; i++) {
    if (gate_present()) {
      dprintf(2, "OPENLOG STH2_GATE released after %d polls\n", i);
      return;
    }
    usleep(200000);
  }
  dprintf(2, "OPENLOG STH2_GATE timeout — proceeding\n");
}

static void logpath(const char *op, const char *p) {
  if (!p) return;
  if (strstr(p, "authtok") || strstr(p, "Store_") || strstr(p, "mcRegistry") ||
      strstr(p, "backup") || strstr(p, "rootcont") || strstr(p, "persist") ||
      strstr(p, "mobicore") || strstr(p, "rpmb")) {
    dprintf(2, "OPENLOG %s(%s)\n", op, p);
  }
}

int open(const char *pathname, int flags, ...) {
  static int (*real_open)(const char *, int, ...);
  if (!real_open) real_open = dlsym(RTLD_NEXT, "open");
  wait_sth2_gate(pathname);
  logpath("open", pathname);
  mode_t mode = 0;
  if (flags & O_CREAT) {
    va_list ap; va_start(ap, flags); mode = va_arg(ap, int); va_end(ap);
    return real_open(pathname, flags, mode);
  }
  return real_open(pathname, flags);
}

int openat(int dirfd, const char *pathname, int flags, ...) {
  static int (*real_openat)(int, const char *, int, ...);
  if (!real_openat) real_openat = dlsym(RTLD_NEXT, "openat");
  wait_sth2_gate(pathname);
  logpath("openat", pathname);
  mode_t mode = 0;
  if (flags & O_CREAT) {
    va_list ap; va_start(ap, flags); mode = va_arg(ap, int); va_end(ap);
    return real_openat(dirfd, pathname, flags, mode);
  }
  return real_openat(dirfd, pathname, flags);
}

FILE *fopen(const char *pathname, const char *mode) {
  static FILE *(*real_fopen)(const char *, const char *);
  if (!real_fopen) real_fopen = dlsym(RTLD_NEXT, "fopen");
  wait_sth2_gate(pathname);
  logpath("fopen", pathname);
  return real_fopen(pathname, mode);
}

int ioctl(int fd, int request, ...) {
  static int (*real_ioctl)(int, int, ...);
  if (!real_ioctl) real_ioctl = dlsym(RTLD_NEXT, "ioctl");
  va_list ap; va_start(ap, request); void *arg = va_arg(ap, void *); va_end(ap);
  int ret = real_ioctl(fd, request, arg);
  if (((request >> 8) & 0xff) == (unsigned)'M') {
    dprintf(2, "OPENLOG ioctl(fd=%d req=0x%x nr=%u) -> %d errno=%d\n",
            fd, request, (request & 0xff), ret, (ret < 0) ? errno : 0);
  }
  return ret;
}
