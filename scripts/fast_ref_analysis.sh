#!/usr/bin/env bash
set -euo pipefail
mkdir -p /home/twrp/analysis
cd /home/twrp/analysis
cp -f /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/artifacts/ref_IvanIsOK_twrp371_recovery.img ./ref.img
cp -f /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/scripts/unpack_bootimg_min.py .
python3 unpack_bootimg_min.py ref.img -o unpacked
rm -rf ramdisk_root
mkdir -p ramdisk_root
cd ramdisk_root
gzip -dc ../unpacked/ramdisk.cpio | cpio -idm >/tmp/cpio.out 2>/tmp/cpio.err || true
echo RAMDISK_TOP
ls | head -40
echo PROPS
for f in prop.default default.prop system/build.prop; do
  if [ -f "$f" ]; then
    echo "== $f =="
    grep -E 'twrp|ro\.product|ro\.build|ro\.hardware|platform' "$f" | head -40 || true
  fi
done
echo RECOVERY_BIN
ls -la sbin/recovery system/bin/recovery 2>/dev/null || true
if command -v strings >/dev/null; then
  strings sbin/recovery 2>/dev/null | grep -E 'TWRP|3\.[0-9]' | head -20 || true
fi
echo AVB
python3 <<'PY'
from pathlib import Path
import struct, hashlib, re
data = Path('/home/twrp/analysis/ref.img').read_bytes()
idx = data.rfind(b'AVBf')
print('AVBf', idx, 'from_end', len(data) - idx)
maj, minr = struct.unpack_from('>II', data, idx + 4)
orig, vb_off, vb_sz = struct.unpack_from('>QQQ', data, idx + 12)
print('ver', maj, minr, 'orig', orig, 'vb_off', vb_off, 'vb_sz', vb_sz)
vb = data[vb_off:vb_off + vb_sz]
print('vbmeta', vb[:4], hashlib.sha256(vb).hexdigest())
for m in re.findall(rb'[ -~]{6,}', vb)[:50]:
    print(m.decode())
PY
echo DONE_FAST
