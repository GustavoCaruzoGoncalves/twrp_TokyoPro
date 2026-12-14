#!/usr/bin/env bash
# Automate L9.17.4: build → flash → N recovery cycles → STH2/CE/KM checks.
# Stop criteria: N consecutive boots with Partition 1 mounted (not formatted).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/scripts/tokyopro-device.sh"

LEVEL_TAG="${LEVEL_TAG:-LEVEL9.17.4-exp}"
CYCLES="${CYCLES:-3}"
LOG_DIR="$ROOT/logs/level9.17/auto"
IMG=""
mkdir -p "$LOG_DIR"

log() { echo "[$(date +%H:%M:%S)] $*"; }

build_img() {
  log "build $LEVEL_TAG"
  LEVEL_TAG="$LEVEL_TAG" bash "$ROOT/scripts/build-recovery-mint.sh"
  IMG="$(ls -t "$ROOT/builds/mint-repro"/twrp-TokyoPro-*-"${LEVEL_TAG}".img 2>/dev/null | head -1)"
  if [ -z "$IMG" ]; then
    # fallback copy path used by some builds
    IMG="$(ls -t "$ROOT/builds/experimental"/twrp-TokyoPro-"${LEVEL_TAG}".img 2>/dev/null | head -1)"
  fi
  [ -n "$IMG" ] && [ -f "$IMG" ] || { log "FAIL: no image for $LEVEL_TAG"; exit 1; }
  cp -f "$IMG" "$ROOT/builds/experimental/twrp-TokyoPro-${LEVEL_TAG}.img"
  IMG="$ROOT/builds/experimental/twrp-TokyoPro-${LEVEL_TAG}.img"
  log "image=$IMG sha=$(sha256sum "$IMG" | awk '{print $1}')"
}

flash_img() {
  log "flash+recovery $IMG"
  tp_flash_and_recovery "$IMG"
  tp_wait_adb recovery 120
  tp_wait_tee 60 || true
}

boot_report() {
  local tag="$1" out="$LOG_DIR/${tag}.txt"
  {
    echo "=== props ==="
    tp_adb shell 'getprop | grep tokyopro' 2>/dev/null || true
    echo "=== level ==="
    tp_adb shell getprop ro.twrp.tokyopro.level 2>/dev/null || true
    echo "=== STH2 dmesg ==="
    tp_adb shell 'dmesg | grep -iE "Partition 1|STH2|mc_ret|res 32|Mounting partition"' 2>/dev/null || true
    echo "=== Store ==="
    tp_adb shell 'ls -la /mnt/vendor/persist/mcRegistry/Store_1.tf; md5sum /mnt/vendor/persist/mcRegistry/Store_1.tf' 2>/dev/null || true
    echo "=== openlog gate ==="
    tp_adb shell 'grep -E "STH2_GATE|Store_1|LOAD_TOKEN|nr=3" /cache/tokyopro_mobicore_openlog.txt | tail -40' 2>/dev/null || true
  } >"$out" 2>&1
  log "report → $out"
}

sth2_ok() {
  # Success = mounted without format this boot (prefer mounted line; reject format-only)
  local d
  d="$(tp_adb shell 'dmesg | grep -iE "Partition 1 successfully"' 2>/dev/null | tr -d '\r' || true)"
  echo "$d" | grep -q "successfully mounted" || return 1
  # If formatted earlier in same boot, still fail persistence goal
  if echo "$d" | grep -q "successfully formatted"; then
    return 1
  fi
  return 0
}

stability_loop() {
  local ok=0 i
  for i in $(seq 1 "$CYCLES"); do
    log "stability cycle $i/$CYCLES"
    if [ "$i" -gt 1 ]; then
      tp_adb reboot recovery 2>/dev/null || true
      sleep 8
      # stock may steal recovery — reflash if level missing
      if ! tp_wait_adb recovery 90; then
        log "not in recovery — reflash"
        flash_img
      fi
      lvl="$(tp_adb shell getprop ro.twrp.tokyopro.level 2>/dev/null | tr -d '\r' || true)"
      case "$lvl" in
        *9.17.4*) ;;
        *) log "wrong level '$lvl' — reflash"; flash_img ;;
      esac
      tp_wait_tee 60 || true
    fi
    boot_report "cycle-${i}"
    if sth2_ok; then
      ok=$((ok + 1))
      log "cycle $i STH2 OK (mounted, no format) streak=$ok"
    else
      ok=0
      log "cycle $i STH2 FAIL — streak reset"
      # keep going; gather evidence
    fi
  done
  [ "$ok" -ge "$CYCLES" ]
}

main() {
  if [ "${SKIP_BUILD:-0}" != 1 ]; then
    build_img
  else
    IMG="${1:-$ROOT/builds/experimental/twrp-TokyoPro-${LEVEL_TAG}.img}"
    [ -f "$IMG" ] || { log "missing $IMG"; exit 1; }
  fi
  flash_img
  boot_report "boot0-fresh"
  if stability_loop; then
    log "SUCCESS: $CYCLES consecutive STH2 mounts"
    exit 0
  fi
  log "STH2 not stable yet — see $LOG_DIR"
  exit 1
}

main "$@"
