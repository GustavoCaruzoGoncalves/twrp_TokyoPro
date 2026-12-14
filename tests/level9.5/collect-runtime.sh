#!/usr/bin/env bash
# Level 9.5 — coleta runtime não destrutiva (sem flash / sem escrita em partições).
# Uso: SERIAL=EYDYTOAQAYLROBWO ./tests/level9.5/collect-runtime.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${OUT:-$ROOT/logs/level9.5-investigation/runtime-$STAMP}"
mkdir -p "$OUT"
ADB=(adb -s "$SERIAL")

run() { echo 2512 | sudo -S "${ADB[@]}" "$@" 2>/dev/null; }

{
  echo "=== L9.5 runtime $STAMP ==="
  echo "host=$(hostname) serial=$SERIAL"
  run getprop ro.twrp.tokyopro.level
  run getprop keymaster_ver
  run getprop ro.hardware
  echo "--- init.svc ---"
  run shell 'getprop | grep init.svc | grep -iE "tokyopro|hwservice|keymaster|gatekeeper|mobicore|trustonic|tee|allocator"'
  echo "--- processes ---"
  run shell 'ps -A | grep -iE "mcDriver|allocator|tee@|teeregistry|keymaster@4|gatekeeper@1|hwservicemanager" | grep -v grep || true'
  echo "--- nodes ---"
  run shell 'ls -laZ /dev/mobicore /dev/mobicore-user /dev/rpmb0 /dev/t-base-tui 2>&1'
  echo "--- persist paths ---"
  run shell 'stat /mnt/vendor/persist 2>&1; cat /proc/mounts | grep -i persist || echo no_persist_mount; ls -la /persist /mnt/vendor/persist/mcRegistry /mnt/vendor/persist/backup 2>&1 | head -40'
  echo "--- dmesg trustonic ---"
  run shell 'dmesg | grep -iE "Trustonic|mobicore|mcDriver|rpmb_open|rpmb_gp|teeKeyMaster|GateKeeper|admin_open|request_send|mcp_cmd"'
} | tee "$OUT/snapshot.txt"

echo "Wrote $OUT/snapshot.txt"
