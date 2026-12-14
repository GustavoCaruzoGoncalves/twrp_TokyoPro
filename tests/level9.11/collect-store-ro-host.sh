#!/usr/bin/env bash
# L9.11 — coleta RO de Store/authtok para o HOST (nunca escreve na persist do device).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
OUT="${OUT:-$ROOT/logs/level9.11-store-forensics/collect-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT/evidence-ro"

adb() { command adb -s "$SERIAL" "$@"; }

{
  echo "=== $(date -Iseconds) ==="
  adb get-state
  adb shell getprop ro.twrp.tokyopro.level
  line=$(adb shell 'grep " /mnt/vendor/persist " /proc/mounts' | tr -d '\r')
  echo "mount=$line"
  case "$line" in
    *tmpfs*) echo "FAIL_TMPFS"; exit 2 ;;
    *" rw,"*|*" rw "*) echo "FAIL_RW"; exit 3 ;;
    *" ro,"*|*" ro "*)
      case "$line" in
        *mmcblk0p22*|*by-name/persist*) echo "MOUNT_RO_PHYSICAL_OK" ;;
        *) echo "FAIL_SOURCE"; exit 4 ;;
      esac
      ;;
    *) echo "FAIL_NO_MOUNT"; exit 5 ;;
  esac

  STORE=/mnt/vendor/persist/mcRegistry/Store_1.tf
  AUTH=/mnt/vendor/persist/backup/00000000.authtokcont
  adb shell "stat $STORE; stat $AUTH; ls -Z $STORE $AUTH"
  adb shell "cat $STORE" > "$OUT/evidence-ro/Store_1.tf.bin"
  adb shell "cat $AUTH" > "$OUT/evidence-ro/00000000.authtokcont.bin"
  sha256sum "$OUT/evidence-ro"/*
  wc -c "$OUT/evidence-ro"/*
  # verify still RO
  adb shell 'grep " /mnt/vendor/persist " /proc/mounts'
} | tee "$OUT/report.txt"
echo "OUT=$OUT"
