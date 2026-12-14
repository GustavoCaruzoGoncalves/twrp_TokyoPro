#!/usr/bin/env bash
set -euo pipefail
OUT="${1:-/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/device_dump_20261211-124527}"
MTK="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/tools/mtkclient"
mkdir -p "$OUT"
cd "$MTK"
PARTS="recovery,recovery2,boot,boot2,vbmeta,vbmeta_system,vbmeta_vendor,dtbo"
FILES="$OUT/recovery.img,$OUT/recovery2.img,$OUT/boot.img,$OUT/boot2.img,$OUT/vbmeta.img,$OUT/vbmeta_system.img,$OUT/vbmeta_vendor.img,$OUT/dtbo.img"
echo "WSL MTK READ-ONLY dump -> $OUT"
echo "Waiting for USB BROM/preloader via usbipd..."
# flags after subcommand
python3 mtk.py r --skipwdt "$PARTS" "$FILES"
echo DUMP_OK
