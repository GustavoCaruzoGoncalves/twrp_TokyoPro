#!/usr/bin/env bash
# TokyoPro device helpers — LK fastboot, recovery flash, stock bounce with auto-reflash.
# Usage:
#   source scripts/tokyopro-device.sh
#   tp_flash_and_recovery builds/experimental/twrp-TokyoPro-LEVEL9.17.2-exp.img
#   tp_bounce_stock_then_twrp <recovery.img>
set -euo pipefail

TP_SUDO_PASS="${TP_SUDO_PASS:-}"
TP_SERIAL="${TP_SERIAL:-EYDYTOAQAYLROBWO}"
TP_FB_SETTLE_S="${TP_FB_SETTLE_S:-12}"

tp_sudo() { echo "$TP_SUDO_PASS" | sudo -S "$@" 2>/dev/null; }

tp_adb() { tp_sudo adb "$@"; }
tp_fb()  { tp_sudo fastboot "$@"; }

tp_adb_state() { tp_adb get-state 2>/dev/null || true; }

tp_fb_userspace() {
  # stdout-only parse; ignore sudo noise
  tp_fb getvar is-userspace 2>/dev/null | tr -d '\r' | awk -F': *' '/^is-userspace/{print $2; exit}'
}

tp_fb_has_device() {
  tp_fb devices 2>/dev/null | grep -q "$TP_SERIAL"
}

tp_wait_adb() {
  local want="${1:-recovery}" max="${2:-90}" i st
  for i in $(seq 1 "$max"); do
    st="$(tp_adb_state)"
    [ "$st" = "$want" ] && return 0
    sleep 1
  done
  echo "tp_wait_adb: timeout want=$want" >&2
  return 1
}

tp_wait_tee() {
  local max="${1:-45}" i d
  for i in $(seq 1 "$max"); do
    d="$(tp_adb shell getprop tokyopro.tee.daemon 2>/dev/null | tr -d '\r')"
    [ "$d" = "1" ] && return 0
    sleep 1
  done
  echo "tp_wait_tee: timeout" >&2
  return 1
}

tp_wait_lk() {
  # Ensure LK fastboot (NOT fastbootd).
  local max="${1:-90}" i us
  for i in $(seq 1 "$max"); do
    if tp_fb_has_device; then
      us="$(tp_fb_userspace)"
      if [ "$us" = "yes" ]; then
        echo "tp_wait_lk: fastbootd → reboot bootloader"
        tp_fb reboot-bootloader 2>/dev/null || tp_fb reboot bootloader 2>/dev/null || true
        sleep 6
        continue
      fi
      # LK (is-userspace=no or empty)
      sleep "$TP_FB_SETTLE_S"
      if ! tp_fb_has_device; then
        sleep 2
        continue
      fi
      us="$(tp_fb_userspace)"
      if [ "$us" = "yes" ]; then
        continue
      fi
      echo "tp_wait_lk: OK (settle ${TP_FB_SETTLE_S}s, is-userspace=${us:-no})"
      return 0
    fi
    st="$(tp_adb_state)"
    if [ "$st" = "recovery" ] || [ "$st" = "device" ]; then
      echo "tp_wait_lk: adb=$st → reboot bootloader"
      tp_adb reboot bootloader 2>/dev/null || true
      sleep 6
      continue
    fi
    sleep 1
  done
  echo "tp_wait_lk: timeout — precisa LK fastboot" >&2
  return 1
}

tp_flash_recovery() {
  local img="$1"
  [ -f "$img" ] || { echo "missing $img" >&2; return 1; }
  tp_wait_lk
  tp_fb flash recovery "$img"
  # flash can leave LK "busy"; extra settle before reboot-recovery
  sleep 3
}

tp_reboot_recovery() {
  # Stay in LK; do NOT adb-reboot-bootloader on retry (that loops).
  local tries=6 t settle rc
  for t in $(seq 1 "$tries"); do
    if ! tp_fb_has_device; then
      # Maybe already in recovery from a prior OKAY we missed
      if [ "$(tp_adb_state)" = "recovery" ]; then
        echo "tp_reboot_recovery: already recovery"
        return 0
      fi
      echo "tp_reboot_recovery: no fastboot — waiting LK"
      tp_wait_lk || return 1
    fi
    us="$(tp_fb_userspace)"
    if [ "$us" = "yes" ]; then
      echo "tp_reboot_recovery: fastbootd → LK"
      tp_fb reboot-bootloader 2>/dev/null || tp_fb reboot bootloader 2>/dev/null || true
      sleep 8
      continue
    fi
    settle=$((TP_FB_SETTLE_S + t * 2))
    echo "tp_reboot_recovery: settle ${settle}s (try $t/$tries)"
    sleep "$settle"
    set +e
    tp_fb reboot-recovery > /tmp/tp_rr.txt 2>&1
    rc=$?
    set -e
    cat /tmp/tp_rr.txt >&2 || true
    # Success if OKAY printed OR device reaches recovery soon (some builds omit OKAY)
    if grep -q OKAY /tmp/tp_rr.txt 2>/dev/null || tp_wait_adb recovery 40; then
      echo "tp_reboot_recovery: OK"
      return 0
    fi
    echo "tp_reboot_recovery: try $t rc=$rc" >&2
    sleep 2
  done
  return 1
}

tp_flash_and_recovery() {
  tp_flash_recovery "$1"
  tp_reboot_recovery
}

# Stock Android rewrites recovery — always reflash TWRP after stock boot.
tp_bounce_stock_then_twrp() {
  local img="$1"
  [ -f "$img" ] || { echo "missing $img" >&2; return 1; }

  echo "tp_bounce: → Android (stock will restore recovery)"
  tp_wait_lk
  tp_fb reboot
  tp_wait_adb device 180 || true
  local i bc
  for i in $(seq 1 90); do
    bc="$(tp_adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
    [ "$bc" = "1" ] && break
    sleep 2
  done
  echo "tp_bounce: Android boot_completed=${bc:-0}; wait TEE settle"
  sleep 20
  tp_adb shell 'getprop init.svc.mobicore; ps -A | grep mcDriver | grep -v grep' || true

  echo "tp_bounce: → bootloader then REFLASH TWRP (stock overwrote recovery)"
  tp_adb reboot bootloader
  sleep 5
  tp_flash_and_recovery "$img"
  tp_wait_tee 45 || true
  echo "tp_bounce: TWRP level=$(tp_adb shell getprop ro.twrp.tokyopro.level | tr -d '\r')"
}

tp_sth2_snapshot() {
  tp_adb shell 'echo LEVEL=$(getprop ro.twrp.tokyopro.level);
echo DATA_MCR=$(getprop tokyopro.persist.data_mcregistry);
sha256sum /mnt/vendor/persist/mcRegistry/Store_1.tf;
wc -c /mnt/vendor/persist/mcRegistry/Store_1.tf;
tr "\0" "\n" < /proc/$(pidof mcDriverDaemon)/environ | grep AUTH || echo NO_AUTH;
cat /proc/$(pidof mcDriverDaemon)/status 2>/dev/null | grep Uid || true;
getprop tokyopro.tee.daemon; getprop tokyopro.tee.swd; getprop tokyopro.tee.km;
dmesg | grep -E "Partition 1|STH2|corrupted|formatted|successfully mounted|admin_open|mc_ret"'
}
