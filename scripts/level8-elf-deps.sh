#!/bin/bash
set -eu
EXP=/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/firmware_stock_search_20261211/trustonic_export/vendor
OUT=/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/firmware_stock_search_20261211/extract/level8_elf_deps.txt
{
  echo "# Level 8 ELF dependency analysis"
  for f in \
    bin/mcDriverDaemon \
    "bin/hw/android.hardware.keymaster@4.0-service.trustonic" \
    "bin/hw/android.hardware.gatekeeper@1.0-service" \
    "bin/hw/vendor.trustonic.tee@1.0-service" \
    "bin/hw/vendor.trustonic.teeregistry@1.0-service" \
    lib64/libMcClient.so \
    lib64/libTEECommon.so \
    lib64/hw/kmsetkey.trustonic.so \
    lib64/hw/libMcGatekeeper.so
  do
    p="$EXP/$f"
    echo
    echo "== $f =="
    if [ ! -f "$p" ]; then echo MISSING; continue; fi
    file "$p" 2>/dev/null || true
    readelf -h "$p" 2>/dev/null | egrep "Class|Machine|Type:|Entry" || true
    echo NEEDED:
    readelf -d "$p" 2>/dev/null | grep NEEDED || true
    echo SONAME:
    readelf -d "$p" 2>/dev/null | grep SONAME || true
  done
  echo
  echo "== mcRegistry listing =="
  ls -la "$EXP/app/mcRegistry" || true
} | tee "$OUT"
