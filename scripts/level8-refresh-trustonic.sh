#!/bin/bash
set -eu
ROOT=/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/firmware_stock_search_20261211
RAW=$ROOT/extract/vendor_raw.img
MNT=$ROOT/extract/vendor_mnt
EXP=$ROOT/trustonic_export/vendor
mkdir -p "$MNT"
if ! mountpoint -q "$MNT"; then
  mount -o loop,ro "$RAW" "$MNT"
fi
echo "mcRegistry stock count: $(ls "$MNT/app/mcRegistry" | wc -l)"
rm -rf "$EXP/app/mcRegistry"
mkdir -p "$EXP/app"
cp -a "$MNT/app/mcRegistry" "$EXP/app/"
echo "export mcRegistry count: $(ls "$EXP/app/mcRegistry" | wc -l)"

libs=(
  "lib64/android.hardware.keymaster@4.0.so"
  "lib64/android.hardware.gatekeeper@1.0.so"
  "lib64/libgatekeeper.so"
  "lib64/libhidltransport.so"
  "lib64/libhwbinder.so"
  "lib64/libkeymaster4.so"
  "lib64/libkeymaster4support.so"
  "lib64/hw/gatekeeper.mt6765.so"
  "lib64/hw/gatekeeper.k62v1_64_bsp.so"
  "lib64/hw/android.hardware.gatekeeper@1.0-impl.so"
)
for lib in "${libs[@]}"; do
  if [ -f "$MNT/$lib" ]; then
    mkdir -p "$EXP/$(dirname "$lib")"
    cp -a "$MNT/$lib" "$EXP/$lib"
    echo "copied $lib"
  else
    echo "absent $lib"
  fi
done

tas=(
  020b0000000000000000000000000000.drbin
  030c0000000000000000000000000000.drbin
  05140000000000000000000000000000.drbin
  06090000000000000000000000000000.drbin
  07060000000000000000000000007169.drbin
  40188311faf343488db888ad39496f9a.drbin
  9073f03a9618383bb1856eb3f990babd.drbin
)
for ta in "${tas[@]}"; do
  if [ -f "$MNT/app/mcRegistry/$ta" ]; then
    echo "HAVE $ta"
  else
    echo "STILL_MISSING $ta"
  fi
done

# Search whole vendor for missing TAs
for ta in "${tas[@]}"; do
  if [ ! -f "$EXP/app/mcRegistry/$ta" ]; then
    found=$(find "$MNT" -name "$ta" 2>/dev/null | head -3)
    echo "SEARCH $ta -> ${found:-none}"
  fi
done
