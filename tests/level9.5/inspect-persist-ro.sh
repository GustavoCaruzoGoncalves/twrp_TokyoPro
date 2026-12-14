#!/usr/bin/env bash
# Level 9.5 — inspeção READ-ONLY da partição persist (mmcblk0p22).
# NÃO grava; monta -o ro em /tmp/persist_ro e desmonta ao final.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
OUT="${OUT:-$ROOT/logs/level9.5-investigation}"
mkdir -p "$OUT"
ADB=(adb -s "$SERIAL")
run() { echo 2512 | sudo -S "${ADB[@]}" "$@" 2>/dev/null; }

run shell 'set -e
MP=/tmp/persist_ro_l95
mkdir -p "$MP"
mount -t ext4 -o ro /dev/block/by-name/persist "$MP"
echo "=== persist RO mount OK ==="
ls -la "$MP"
ls -la "$MP/mcRegistry" "$MP/backup" 2>&1
sha256sum "$MP/mcRegistry/Store_1.tf" 2>/dev/null || true
wc -c "$MP/mcRegistry/Store_1.tf" "$MP/backup/00000000.authtokcont" 2>/dev/null || true
echo "=== tmpfs /mnt/vendor/persist (comparar) ==="
stat /mnt/vendor/persist | head -5
sha256sum /mnt/vendor/persist/mcRegistry/Store_1.tf 2>/dev/null || echo "no_tmpfs_store"
umount "$MP"
rmdir "$MP"
echo "umounted OK"
' | tee "$OUT/persist-ro-inspect-$(date +%Y%m%d-%H%M%S).txt"
