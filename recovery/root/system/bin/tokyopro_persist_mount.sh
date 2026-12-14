#!/system/bin/sh
# RO-TEE: mount persist read-only only. Never remount RW. Never start Trustonic.
export PATH=/system/bin:/vendor/bin:/sbin:$PATH
DEV_BYNAME=/dev/block/by-name/persist
MP=/mnt/vendor/persist

log() { echo "tokyopro_persist_ro: $*"; }

mkdir -p "$MP" 2>/dev/null
if grep -q " $MP " /proc/mounts 2>/dev/null; then
  LINE="$(grep " $MP " /proc/mounts | tail -1)"
  case "$LINE" in
    *" rw,"*|*" rw "*| *tmpfs*)
      umount "$MP" 2>/dev/null || umount -l "$MP" 2>/dev/null || true
      ;;
  esac
fi
if ! grep -q " $MP " /proc/mounts 2>/dev/null; then
  mount -t ext4 -o ro,nosuid,nodev,noatime "$DEV_BYNAME" "$MP" || {
    setprop tokyopro.persist.ro 0
    log "mount RO failed"
    exit 1
  }
fi
LINE="$(grep " $MP " /proc/mounts | tail -1)"
case "$LINE" in
  *" ro,"*|*" ro "*)
    setprop tokyopro.persist.ro 1
    setprop tokyopro.persist.rw 0
    setprop tokyopro.persist.available 1
    log "OK $LINE"
    exit 0
    ;;
esac
setprop tokyopro.persist.ro 0
log "not RO: $LINE"
exit 1
