#!/usr/bin/env bash
# Level 9.5 — inventário NEEDED + hash vs stock (host, sem tocar no device).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VR="$ROOT/recovery/root"
STOCK="$ROOT/artifacts/firmware_stock_search_20261211/trustonic_export/vendor"
OUT="${OUT:-$ROOT/logs/level9.5-investigation/abi-inventory.txt}"
RE="${READELF:-$(command -v llvm-readelf || command -v aarch64-linux-gnu-readelf || command -v readelf)}"
mkdir -p "$(dirname "$OUT")"

bins=(
  bin/mcDriverDaemon
  bin/hw/vendor.trustonic.tee@1.0-service
  bin/hw/vendor.trustonic.teeregistry@1.0-service
  bin/hw/android.hardware.keymaster@4.0-service.trustonic
  bin/hw/android.hardware.gatekeeper@1.0-service
  lib64/libMcClient.so
  lib64/libkeymaster4.so
)

{
  echo "=== ABI inventory $(date -Iseconds) readelf=$RE ==="
  for rel in "${bins[@]}"; do
    a="$VR/vendor/$rel"
    b="$STOCK/$rel"
    echo "---- $rel ----"
    if [ -f "$a" ]; then
      sha256sum "$a"
      "$RE" -d "$a" 2>/dev/null | awk '/NEEDED/{print}'
    else
      echo "MISSING recovery"
    fi
    if [ -f "$a" ] && [ -f "$b" ]; then
      ha=$(sha256sum "$a" | awk '{print $1}')
      hb=$(sha256sum "$b" | awk '{print $1}')
      [ "$ha" = "$hb" ] && echo "STOCK_HASH: MATCH" || echo "STOCK_HASH: DIFF"
    else
      echo "STOCK_HASH: n/a"
    fi
  done
} | tee "$OUT"
