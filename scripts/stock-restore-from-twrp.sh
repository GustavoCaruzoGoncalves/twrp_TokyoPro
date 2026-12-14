#!/usr/bin/env bash
# Selective stock restore for TECTOY 5029Y / TokyoPro from TWRP ADB.
# Writes logical images into super by LP extent offsets; physicals by by-name.
# Does NOT touch: recovery, recovery2, preloader, lk, nvram, userdata, metadata, persist.
set -euo pipefail

SERIAL="${SERIAL:-EYDYTOAQAYLROBWO}"
FW="${FW:-$HOME/firmware/5029Y-GB7TBRF2_4FBPTYP0}"
RAW="${RAW:-/tmp/tokyopro_restore/raw}"
LOGDIR="${LOGDIR:-$HOME/android/twrp_TokyoPro/logs/stock-restore-20261211}"
SUDO_PASS="${SUDO_PASS:-}"

mkdir -p "$LOGDIR"
runadb() { echo "$SUDO_PASS" | sudo -S adb -s "$SERIAL" "$@"; }
log() { echo "[$(date -Is)] $*" | tee -a "$LOGDIR/twrp-dd.log"; }

echo "$SUDO_PASS" | sudo -S chmod a+rw /dev/bus/usb/001/* 2>/dev/null || true
state=$(runadb get-state)
log "adb state=$state"
[[ "$state" == "recovery" ]] || { log "ERROR: need TWRP recovery, got $state"; exit 1; }

model=$(runadb shell getprop ro.product.model | tr -d '\r')
device=$(runadb shell getprop ro.product.device | tr -d '\r')
twrp=$(runadb shell getprop ro.twrp.version | tr -d '\r')
serial=$(runadb shell getprop ro.serialno | tr -d '\r')
log "model=$model device=$device twrp=$twrp serial=$serial"
[[ "$serial" == "$SERIAL" ]] || { log "ERROR: serial mismatch"; exit 1; }
[[ "$device" == "TokyoPro" || "$model" == "TECTOY_5029Y" ]] || { log "ERROR: not TokyoPro"; exit 1; }

# Preserve recovery hash
rec=$(runadb shell 'dd if=/dev/block/by-name/recovery bs=1M count=32 2>/dev/null | sha256sum' | awk '{print $1}')
log "recovery_before=$rec"
[[ "$rec" == "7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f" ]] || \
  log "WARN: recovery hash unexpected (continuing; will still not overwrite recovery)"

# Verify raw sizes
declare -A EXPECT=( [odm]=1613824 [product]=1655918592 [system]=2497888256 [vendor]=427597824 )
for p in odm vendor system product; do
  sz=$(stat -c%s "$RAW/$p.raw")
  [[ "$sz" -eq "${EXPECT[$p]}" ]] || { log "ERROR: $p.raw size $sz != ${EXPECT[$p]}"; exit 1; }
done

# Unmount anything on mapper
runadb shell 'umount /system /vendor /odm /product /tmp/system_ro /tmp/odm_ro 2>/dev/null; true'

# Ensure stock superheader present
hdr=$(runadb shell 'dd if=/dev/block/by-name/super bs=4096 count=256 2>/dev/null | sha256sum' | awk '{print $1}')
log "superheader_now=$hdr"
if [[ "$hdr" != "57800eea0c11a035d9d8e4129a6259e0922f0df4c55e47214de512f9797dcbe4" ]]; then
  log "Rewriting superheader"
  runadb push "$FW/superheader.img" /tmp/superheader.img
  runadb shell 'dd if=/tmp/superheader.img of=/dev/block/by-name/super bs=4096 count=256 conv=fsync; sync'
fi

# LP extent byte offsets (from FOTA superheader slot0)
# odm:1048576 product:3145728 system:1659895808 vendor:4158652416
flash_logical() {
  local name="$1" offset="$2" size="$3"
  local host="$RAW/$name.raw"
  log "LOGICAL $name offset=$offset size=$size host=$(sha256sum "$host" | awk '{print $1}')"
  # Stream via adb exec-out reverse: push to device tmp if small, else chunked dd
  # Use seek in 512-byte sectors
  local seek=$((offset / 512))
  local count=$((size / 512))
  [[ $((offset % 512)) -eq 0 ]] || { log "ERROR: offset not sector aligned"; exit 1; }
  [[ $((size % 512)) -eq 0 ]] || { log "ERROR: size not sector aligned"; exit 1; }

  # Push to /tmp then dd — needs free space on recovery ramdisk/tmp
  # For large images, stream: dd on host | adb shell dd
  log "Writing $name via streamed dd (seek=$seek count=$count)"
  # shellcheck disable=SC2024
  dd if="$host" bs=4M status=progress \
    | runadb shell "dd of=/dev/block/by-name/super bs=512 seek=$seek count=$count conv=fsync"
  sync
  log "LOGICAL $name DONE"
}

flash_logical odm     1048576    1613824
flash_logical vendor  4158652416 427597824
flash_logical system  1659895808 2497888256
flash_logical product 3145728    1655918592

flash_phys() {
  local part="$1" img="$2"
  local h
  h=$(sha256sum "$img" | awk '{print $1}')
  log "PHYS $part img=$(basename "$img") sha=$h"
  if file "$img" | grep -qi sparse || python3 -c "import struct,sys;d=open(sys.argv[1],'rb').read(4);sys.exit(0 if d==b'\\x3a\\xff\\x26\\xed' or d==bytes.fromhex('ed26ff3a') else 1)" "$img"; then
    local raw="/tmp/tokyopro_restore/raw/${part}.phys.raw"
    mkdir -p /tmp/tokyopro_restore/raw
    if [[ ! -f "$raw" ]] || [[ "$img" -nt "$raw" ]]; then
      simg2img "$img" "$raw"
    fi
    img="$raw"
  fi
  local size
  size=$(stat -c%s "$img")
  local psize
  psize=$(runadb shell "blockdev --getsize64 /dev/block/by-name/$part" | tr -d '\r')
  log "PHYS $part img_size=$size part_size=$psize"
  [[ "$size" -le "$psize" ]] || { log "ERROR: image larger than partition"; exit 1; }
  dd if="$img" bs=4M status=progress \
    | runadb shell "dd of=/dev/block/by-name/$part bs=4M conv=fsync"
  # zero-pad not required; stock images smaller than vbmeta/tee partitions OK
  log "PHYS $part DONE"
}

flash_phys oem "$FW/oem.img"
flash_phys boot "$FW/boot.img"
flash_phys dtbo "$FW/dtbo.img"
flash_phys tee1 "$FW/tee.img"
flash_phys tee2 "$FW/tee.img"
flash_phys vbmeta "$FW/vbmeta.img"
flash_phys vbmeta_system "$FW/vbmeta_system.img"
flash_phys vbmeta_vendor "$FW/vbmeta_vendor.img"

# Verify recovery untouched
rec2=$(runadb shell 'dd if=/dev/block/by-name/recovery bs=1M count=32 2>/dev/null | sha256sum' | awk '{print $1}')
log "recovery_after=$rec2"
[[ "$rec2" == "$rec" ]] || { log "ERROR: recovery changed!"; exit 1; }

log "ALL_WRITES_OK"
runadb shell 'sync; echo CAP=$(cat /sys/class/power_supply/battery/capacity); echo STATUS=$(cat /sys/class/power_supply/battery/status)'
