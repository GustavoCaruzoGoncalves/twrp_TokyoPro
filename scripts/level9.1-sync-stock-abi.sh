#!/usr/bin/env bash
# Sync Level 9.1 stock ABI/HIDL blobs from artifacts into recovery/root.
# Source: artifacts/level9.1_stock_abi_20261211 (pulled from stock v4FBP-0).
set -euo pipefail
DT="$(cd "$(dirname "$0")/.." && pwd)"
ART="${STOCK_ABI_ART:-$DT/artifacts/level9.1_stock_abi_20261211}"
test -d "$ART/system_lib64" || { echo "missing $ART"; exit 1; }

mkdir -p "$DT/recovery/root/system/lib64/hw" \
         "$DT/recovery/root/system/bin/hw" \
         "$DT/recovery/root/vendor/lib64"

cp -a "$ART/system_lib64/"*.so "$DT/recovery/root/system/lib64/"
cp -a "$ART/system_lib64/hw/"*.so "$DT/recovery/root/system/lib64/hw/"
cp -a "$ART/bins/android.hidl.allocator@1.0-service" \
      "$DT/recovery/root/system/bin/hw/"
chmod 755 "$DT/recovery/root/system/bin/hw/android.hidl.allocator@1.0-service"
chmod 755 "$DT/recovery/root/system/bin/tokyopro_trustonic_start.sh" 2>/dev/null || true

cp -a "$ART/vendor_lib64/libpuresoftkeymasterdevice.so" "$DT/recovery/root/vendor/lib64/"
cp -a "$ART/vendor_lib64/libkeymaster_portable.so" "$DT/recovery/root/vendor/lib64/"
cp -a "$ART/vendor_lib64/libkeymaster_messages.so" "$DT/recovery/root/vendor/lib64/"
# Mirror ABI into system/lib64 so TWRP soft copies cannot shadow Trustonic
cp -a "$ART/vendor_lib64/libpuresoftkeymasterdevice.so" "$DT/recovery/root/system/lib64/"
cp -a "$ART/vendor_lib64/libkeymaster_portable.so" "$DT/recovery/root/system/lib64/"
cp -a "$ART/vendor_lib64/libkeymaster_messages.so" "$DT/recovery/root/system/lib64/"

echo "Synced stock ABI/HIDL into recovery/root from $ART"
sha256sum \
  "$DT/recovery/root/system/lib64/libhidlmemory.so" \
  "$DT/recovery/root/system/lib64/libpuresoftkeymasterdevice.so" \
  "$DT/recovery/root/vendor/lib64/libkeymaster_portable.so"
