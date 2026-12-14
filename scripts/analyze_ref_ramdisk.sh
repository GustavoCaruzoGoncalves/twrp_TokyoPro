#!/usr/bin/env bash
set -euo pipefail
IMG="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/ref_IvanIsOK_twrp371_recovery.img"
OUT="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/ref_analysis"
STOCK="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/stock_dump_k62v1/boot.img"
mkdir -p "$OUT/unpacked" "$OUT/ramdisk/root"
python3 /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/scripts/unpack_bootimg_min.py "$IMG" -o "$OUT/unpacked"
python3 /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/scripts/analyze_bootimg_deep.py "$STOCK" -o "$OUT/stock_boot.json" || true
python3 /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/scripts/analyze_bootimg_deep.py "$IMG" -o "$OUT/ref_recovery.json"

cd "$OUT/ramdisk"
rm -f ramdisk.cpio
if gzip -t "$OUT/unpacked/ramdisk.cpio" 2>/dev/null; then
  gzip -dc "$OUT/unpacked/ramdisk.cpio" > ramdisk.cpio
else
  cp "$OUT/unpacked/ramdisk.cpio" ramdisk.cpio
fi
rm -rf root
mkdir root
(
  cd root
  cpio -idm < ../ramdisk.cpio >/tmp/cpio.log 2>&1 || true
)
echo "==== ramdisk top ===="
ls -la root | head -40
echo "==== props ===="
for f in root/prop.default root/default.prop root/system/build.prop; do
  if [[ -f "$f" ]]; then
    echo "-- $f --"
    grep -E 'twrp|ro.product|ro.build|ro.hardware|platform' "$f" | head -50 || true
  fi
done
echo "==== recovery binary ===="
ls -la root/sbin/recovery root/system/bin/recovery 2>/dev/null || true
if command -v strings >/dev/null; then
  strings root/sbin/recovery 2>/dev/null | grep -E 'TWRP|TwRP|3\.[0-9]+\.[0-9]+' | head -30 || true
  strings root/system/bin/recovery 2>/dev/null | grep -E 'TWRP|TwRP|3\.[0-9]+\.[0-9]+' | head -30 || true
fi
echo "==== AVB ===="
python3 - <<'PY'
from pathlib import Path
import struct, hashlib, re
p = Path("/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/ref_IvanIsOK_twrp371_recovery.img")
data = p.read_bytes()
idx = data.rfind(b"AVBf")
print("AVBf at", idx, "from_end", len(data)-idx)
maj, minr = struct.unpack_from(">II", data, idx+4)
orig, vb_off, vb_sz = struct.unpack_from(">QQQ", data, idx+12)
print("footer", maj, minr, "original_image_size", orig, "vbmeta_offset", vb_off, "vbmeta_size", vb_sz)
vb = data[vb_off:vb_off+vb_sz]
print("vbmeta magic", vb[:4], "sha256", hashlib.sha256(vb).hexdigest())
for m in re.findall(rb"[ -~]{6,}", vb)[:40]:
    print(" ", m.decode("ascii", "ignore"))
PY
echo DONE
