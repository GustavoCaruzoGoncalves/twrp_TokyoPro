#!/system/bin/sh
# TokyoPro TWRP-RO — persist READ-ONLY Trustonic bootstrap.
# NEVER remounts persist RW. NEVER touches/probes Store. NEVER formats STH2.
# NEVER calls FBE unlock / de_hidl_unwrap / upgradeKey.
# Requires existing Store_1.tf + authtokcont (baseline PIN/Trustonic).

export PATH=/system/bin:/vendor/bin:/sbin:$PATH

DEV_BYNAME=/dev/block/by-name/persist
MP=/mnt/vendor/persist
STORE_MIN_BYTES=4096
STORE_MAX_BYTES=65536
EXPECT_AUTH_BYTES=152

log() {
  echo "tokyopro_ro: $*"
  ts="$(cat /proc/uptime 2>/dev/null | awk '{print $1}')"
  echo "tokyopro_ro[$ts]: $*"
}

clear_tee_ops() {
  setprop tokyopro.tee.daemon 0
  setprop tokyopro.tee.swd 0
  setprop tokyopro.tee.km 0
  setprop tokyopro.tee.bootstrap 0
  setprop tokyopro.tee.bootstrap_authorized 0
}

fail() {
  code="$1"
  shift
  log "FAIL[$code]: $*"
  setprop tokyopro.persist.available 0
  setprop tokyopro.persist.rw 0
  setprop tokyopro.persist.ro 0
  setprop tokyopro.persist.ready 0
  clear_tee_ops
  setprop tokyopro.ctl.busy 0
  exit 1
}

if [ "$(getprop tokyopro.trustonic.bootstrapped)" = "1" ] && \
   [ "$(getprop tokyopro.tee.bootstrap_authorized)" = "1" ]; then
  log "idempotent: already bootstrapped"
  exit 0
fi

if [ "$(getprop tokyopro.ctl.busy)" = "1" ]; then
  log "idempotent: busy"
  exit 0
fi
setprop tokyopro.ctl.busy 1
setprop tokyopro.mode ro
clear_tee_ops
setprop tokyopro.persist.rw 0
setprop tokyopro.persist.ro 0

[ -e "$DEV_BYNAME" ] || { setprop tokyopro.ctl.busy 0; fail absent "missing $DEV_BYNAME"; }
REAL="$(readlink -f "$DEV_BYNAME" 2>/dev/null || echo "$DEV_BYNAME")"
case "$REAL" in
  /dev/block/mmcblk0p22) ;;
  *)
    case "$(readlink -f /dev/block/by-name/persist 2>/dev/null)" in
      /dev/block/mmcblk0p22) REAL=/dev/block/mmcblk0p22 ;;
      *) setprop tokyopro.ctl.busy 0; fail absent "persist not p22: $REAL" ;;
    esac
    ;;
esac
log "persist block=$REAL"

mkdir -p "$MP" 2>/dev/null

# Unmount wrong mounts; NEVER remount RW
if grep -q " $MP " /proc/mounts 2>/dev/null; then
  LINE="$(grep " $MP " /proc/mounts | tail -1)"
  case "$LINE" in
    *tmpfs*)
      log "umount tmpfs"
      umount "$MP" 2>/dev/null || umount -l "$MP" 2>/dev/null || true
      ;;
    *" rw,"*|*" rw "*)
      log "umount RW persist — RO session forbids RW"
      umount "$MP" 2>/dev/null || umount -l "$MP" 2>/dev/null || true
      ;;
    *" ro,"*|*" ro "*)
      case "$LINE" in
        *mmcblk0p22*|*by-name/persist*) log "already RO physical" ;;
        *) umount "$MP" 2>/dev/null || umount -l "$MP" 2>/dev/null || true ;;
      esac
      ;;
    *)
      umount "$MP" 2>/dev/null || umount -l "$MP" 2>/dev/null || true
      ;;
  esac
fi

if ! grep -q " $MP " /proc/mounts 2>/dev/null; then
  log "mounting $REAL -> $MP (ext4, ro)"
  if ! mount -t ext4 -o ro,nosuid,nodev,noatime "$REAL" "$MP"; then
    if ! mount -t ext4 -o ro,nosuid,nodev,noatime "$DEV_BYNAME" "$MP"; then
      setprop tokyopro.ctl.busy 0
      fail mount_fail "ext4 RO mount failed"
    fi
  fi
fi

LINE="$(grep " $MP " /proc/mounts | tail -1)"
log "mounts: $LINE"
case "$LINE" in *tmpfs*) setprop tokyopro.ctl.busy 0; fail tmpfs "$LINE" ;; esac
case "$LINE" in *" ro,"*|*" ro "*) ;; *) setprop tokyopro.ctl.busy 0; fail not_ro "expected RO: $LINE" ;; esac
case "$LINE" in *mmcblk0p22*|*by-name/persist*) ;; *) setprop tokyopro.ctl.busy 0; fail bad_source "$LINE" ;; esac

# Refuse RW probe / chown / mkdir on persist
setprop tokyopro.persist.rw 0
setprop tokyopro.persist.ro 1
setprop tokyopro.persist.source "$REAL"
setprop tokyopro.persist.opts "ro,ext4"
log "persist.ro=1 persist.rw=0"

STORE="$MP/mcRegistry/Store_1.tf"
AUTH="$MP/backup/00000000.authtokcont"

[ -f "$AUTH" ] || { setprop tokyopro.ctl.busy 0; fail absent "authtokcont missing"; }
[ -f "$STORE" ] || { setprop tokyopro.ctl.busy 0; fail absent "Store_1.tf missing (RO refuses create/format)"; }
[ ! -d "$STORE" ] || { setprop tokyopro.ctl.busy 0; fail is_dir "Store is directory"; }

SZ_AUTH="$(wc -c < "$AUTH" | tr -d ' ')"
SZ_STORE="$(wc -c < "$STORE" | tr -d ' ')"
setprop tokyopro.persist.auth_bytes "$SZ_AUTH"
setprop tokyopro.persist.store_bytes "$SZ_STORE"
setprop tokyopro.persist.store_present 1
log "store_bytes=$SZ_STORE auth_bytes=$SZ_AUTH"

[ "$SZ_AUTH" = "$EXPECT_AUTH_BYTES" ] || { setprop tokyopro.ctl.busy 0; fail auth_size "$SZ_AUTH"; }
[ "$SZ_STORE" -ge "$STORE_MIN_BYTES" ] || { setprop tokyopro.ctl.busy 0; fail truncated "$SZ_STORE"; }
[ "$SZ_STORE" -le "$STORE_MAX_BYTES" ] || { setprop tokyopro.ctl.busy 0; fail too_large "$SZ_STORE"; }

MAGIC_HEX="$(dd if="$STORE" bs=1 count=4 2>/dev/null | od -An -tx1 | tr -d ' \n')"
case "$MAGIC_HEX" in
  53465334)
    setprop tokyopro.persist.store_magic SFS4
    setprop tokyopro.persist.store_diagnostic 1
    ;;
  *) setprop tokyopro.ctl.busy 0; fail unknown_magic "$MAGIC_HEX" ;;
esac

if command -v sha256sum >/dev/null 2>&1; then
  HS="$(sha256sum "$STORE" | awk '{print $1}')"
  setprop tokyopro.persist.store_sha256 "$HS"
  log "store_sha256=$HS"
fi

setprop tokyopro.persist.available 1
setprop tokyopro.persist.ready 1
setprop tokyopro.tee.bootstrap_authorized 1
log "bootstrap_authorized=1 (RO + Store + auth)"

# Auth path on tmpfs only (does not write persist)
ensure_data_vendor_mcregistry() {
  dest=/data/vendor/mcRegistry
  if [ -d /data/vendor ]; then
    case "$(grep ' /data/vendor ' /proc/mounts 2>/dev/null | tail -1)" in
      *tmpfs*) ;;
      *)
        mount -t tmpfs -o mode=0771,uid=1000,gid=1000 tmpfs /data/vendor 2>/dev/null || true
        ;;
    esac
  else
    mkdir -p /data/vendor 2>/dev/null || true
    mount -t tmpfs -o mode=0771,uid=1000,gid=1000 tmpfs /data/vendor 2>/dev/null || true
  fi
  mkdir -p "$dest" 2>/dev/null || true
  ln -sf "$AUTH" "$dest/00000000.authtokcont" 2>/dev/null || true
  [ -e "$dest/00000000.authtokcont" ] && setprop tokyopro.persist.data_mcregistry 1 || setprop tokyopro.persist.data_mcregistry 0
}
ensure_data_vendor_mcregistry || true

svc_bin() {
  case "$1" in
    hidl_memory_l91) echo /system/bin/hw/android.hidl.allocator@1.0-service ;;
    mobicore) echo /vendor/bin/mcDriverDaemon ;;
    trustonic_tee) echo /vendor/bin/hw/vendor.trustonic.tee@1.0-service ;;
    trustonic_teeregistry) echo /vendor/bin/hw/vendor.trustonic.teeregistry@1.0-service ;;
    trustonic_keymaster) echo /vendor/bin/hw/android.hardware.keymaster@4.0-service.trustonic ;;
    trustonic_gatekeeper) echo /vendor/bin/hw/android.hardware.gatekeeper@1.0-service ;;
    *) echo "" ;;
  esac
}

wait_svc_running() {
  name="$1"
  i=0
  while [ "$i" -lt 10 ]; do
    st="$(getprop init.svc."$name")"
    [ "$st" = "running" ] && return 0
    [ "$i" -ge 1 ] && [ "$st" = "stopped" ] && return 1
    i=$((i + 1))
    sleep 1
  done
  return 1
}

start_svc() {
  name="$1"
  [ "$(getprop init.svc."$name")" = "running" ] && { log "already $name"; return 0; }
  bin="$(svc_bin "$name")"
  [ -n "$bin" ] && [ ! -e "$bin" ] && { log "SKIP $name missing $bin"; return 1; }
  log "start $name"
  setprop ctl.start "$name"
  wait_svc_running "$name" || { log "FAIL $name"; return 1; }
  log "OK $name"
  return 0
}

i=0
while [ "$i" -lt 8 ]; do
  getprop init.svc.hwservicemanager | grep -q running && break
  i=$((i + 1))
  sleep 1
done

for n in /dev/mobicore /dev/mobicore-user /dev/rpmb0; do
  [ -e "$n" ] || continue
  case "$n" in
    /dev/mobicore) chmod 0600 "$n" 2>/dev/null; chown system system "$n" 2>/dev/null ;;
    *) chmod 0666 "$n" 2>/dev/null; chown system system "$n" 2>/dev/null ;;
  esac
done

# No LD_PRELOAD STH2 write gate file on persist; only /tmp
rm -f /tmp/tokyopro_sth2_go 2>/dev/null || true
setprop tokyopro.sth2.gate 0

start_svc hidl_memory_l91 || true
start_svc mobicore || {
  setprop tokyopro.tee.bootstrap 0
  fail daemon "mobicore failed"
}

getprop init.svc.mobicore | grep -q running && setprop tokyopro.tee.daemon 1 || setprop tokyopro.tee.daemon 0

# Settle without writing persist; watch for HALTED / format attempts
i=0
halted=0
formatted=0
mounted=0
while [ "$i" -lt 14 ]; do
  if dmesg 2>/dev/null | grep -q "TEE HALTED"; then
    halted=1
    break
  fi
  if dmesg 2>/dev/null | grep -q "Partition 1 successfully formatted"; then
    formatted=1
  fi
  if dmesg 2>/dev/null | grep -q "Partition 1 successfully mounted"; then
    mounted=1
    break
  fi
  i=$((i + 1))
  sleep 1
done

echo ok >/tmp/tokyopro_sth2_go 2>/dev/null || true
setprop tokyopro.sth2.gate 1
setprop tokyopro.sth2.formatted "$formatted"
setprop tokyopro.sth2.mounted "$mounted"

if [ "$halted" = 1 ]; then
  setprop tokyopro.tee.swd 0
  setprop tokyopro.ctl.busy 0
  fail tee_halted "TEE HALTED during RO bootstrap"
fi

# Format on RO must not succeed; if dmesg claims format, abort (integrity risk)
if [ "$formatted" = 1 ]; then
  setprop tokyopro.ctl.busy 0
  fail sth2_format "Partition 1 format seen — abort RO session"
fi

[ "$mounted" = 1 ] && setprop tokyopro.tee.swd 1 || setprop tokyopro.tee.swd 0

sleep 1
start_svc trustonic_tee || true
start_svc trustonic_teeregistry || true
start_svc trustonic_keymaster || true
start_svc trustonic_gatekeeper || true

km=0
if getprop init.svc.trustonic_keymaster | grep -q running; then
  if ! dmesg 2>/dev/null | grep -q "TEE HALTED"; then
    km=1
  fi
fi
setprop tokyopro.tee.km "$km"

# Re-verify Store hash unchanged intent: record current sha for host compare
if command -v sha256sum >/dev/null 2>&1 && [ -f "$STORE" ]; then
  setprop tokyopro.persist.store_sha256_post "$(sha256sum "$STORE" | awk '{print $1}')"
fi

setprop tokyopro.tee.bootstrap 1
setprop tokyopro.trustonic.bootstrapped 1
setprop tokyopro.ctl.busy 0
log "done: RO bootstrap (no persist writes intended)"
exit 0
