#!/usr/bin/env bash
# L9.8 — coleta somente leitura no Android stock (sem root pode falhar em persist).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
OUT="${OUT:-$ROOT/logs/level9.8-stock-comparison/collect-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT"
run(){ echo 2512 | sudo -S adb -s "$SERIAL" "$@"; }
{
  run shell getprop ro.vendor.build.fingerprint
  run shell 'getprop | grep init.svc | grep -iE "mobicore|tee|keymaster|gatekeeper|teeregistry"'
  run shell 'ps -A | grep -iE "mcDriver|keymaster@4|tee@1.0|teeregistry"'
  run shell 'grep persist /proc/mounts'
  run shell 'lshal 2>/dev/null | grep -iE "keymaster@4|trustonic"'
  run logcat -d 2>/dev/null | grep -F "Kinibi Keymaster" | head -10 || true
} | tee "$OUT/report.txt"
echo OUT=$OUT
