#!/usr/bin/env bash
# Level 9.7 — coleta não destrutiva correlacionando TEE HALTED / SIGALRM / persist RO.
# Não faz flash. Não remount RW. Depois da evidência: stop mobicore se em restart loop.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${OUT:-$ROOT/logs/level9.7-investigation/collect-$STAMP}"
mkdir -p "$OUT"
run() { echo 2512 | sudo -S adb -s "$SERIAL" "$@" 2>/dev/null; }

{
  echo "=== L9.7 collect $STAMP ==="
  run shell 'getprop ro.twrp.tokyopro.level; getprop tokyopro.persist.ready; getprop tokyopro.persist.source; getprop tokyopro.persist.opts'
  run shell 'grep " /mnt/vendor/persist " /proc/mounts; touch /mnt/vendor/persist/.l97_probe 2>&1 || echo RO_OK'
  run shell 'getprop | grep init.svc | grep -iE "mobicore|trustonic|hidl_memory|tokyopro|keymaster|gatekeeper"'
  run shell 'ps -A | grep -iE "mcDriver|keymaster@4|tee@|teeregistry|gatekeeper" || true'
  run shell 'dmesg | grep -iE "Trustonic|Mounting partition|TEE HALTED|admin_|wait_mcp|mcp_cmd|signal 14|Service .mobicore|rpmb_gp|request_send|nq_dump|faultRec|mcExcep"'
} | tee "$OUT/report.txt"

# Stop restart loop safely after capture
run shell 'stop mobicore; getprop init.svc.mobicore' | tee -a "$OUT/report.txt"
echo "OUT=$OUT"
