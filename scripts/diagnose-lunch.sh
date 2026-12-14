#!/usr/bin/env bash
set -eo pipefail
cd /home/twrp/android
export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C
export TOP=/home/twrp/android
# shellcheck disable=SC1091
source build/envsetup.sh
echo "=== products ==="
lunch 2>&1 | grep -iE 'tokyo|omni_' | head -40 || true
echo "=== lunch omni_TokyoPro-eng ==="
set +e
lunch omni_TokyoPro-eng
echo LUNCH_EXIT:$?
set -e
echo "TARGET_PRODUCT=${TARGET_PRODUCT-}"
echo "TARGET_DEVICE=${TARGET_DEVICE-}"
echo "=== files ==="
ls -la device/TCL/TokyoPro/BoardConfig.mk device/TCL/TokyoPro/AndroidProducts.mk device/TCL/TokyoPro/omni_TokyoPro.mk
echo "=== TW_THEME line ==="
grep -n TW_THEME device/TCL/TokyoPro/BoardConfig.mk || true
echo "=== AndroidProducts ==="
cat device/TCL/TokyoPro/AndroidProducts.mk
echo "=== omni makefile head ==="
sed -n '1,50p' device/TCL/TokyoPro/omni_TokyoPro.mk
echo "=== get_build_var ==="
get_build_var TW_THEME || true
get_build_var BOARD_KERNEL_BASE || true
