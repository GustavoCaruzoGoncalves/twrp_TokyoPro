#!/sbin/sh
# TokyoPro Level 7 — diagnóstico RO (não altera partições)
OUT=/tmp/tokyopro_diag.txt
{
  echo "=== TokyoPro diag $(date) ==="
  getprop ro.twrp.version 2>/dev/null
  getprop ro.build.display.id 2>/dev/null
  echo "--- crypto props ---"
  getprop | grep -iE "crypto|keymaster|gatekeeper|trustonic|mobicore|fbe|fscrypt"
  echo "--- TEE nodes ---"
  ls -la /dev/mobicore* /dev/rpmb0 /dev/tee* /dev/teei* /dev/ut_keymaster 2>&1
  echo "--- mapper ---"
  ls -la /dev/block/mapper/ 2>&1
  for p in system vendor odm; do
    echo -n "mount_$p="
    mkdir -p /tmp/diag_$p
    mount -t ext4 -o ro /dev/block/mapper/$p /tmp/diag_$p 2>&1
    echo " rc=$?"
    umount /tmp/diag_$p 2>/dev/null
  done
  echo "--- userdata head (16B @0 and @1024) ---"
  dd if=/dev/block/by-name/userdata bs=1 count=16 2>/dev/null | xxd
  dd if=/dev/block/by-name/userdata bs=1 skip=1024 count=16 2>/dev/null | xxd
  echo "--- metadata ---"
  ls -la /metadata 2>&1
  echo "--- microsd/otg ---"
  ls /dev/block/mmcblk1* /dev/block/sd* 2>&1
  ls /sys/devices/platform/externdevice/mmc_host/mmc1 2>&1 | head
  ls /sys/devices/platform/mt_usb/musb-hdrc/usb1 2>&1 | head
  echo "=== end ==="
} >"$OUT" 2>&1
echo "Wrote $OUT"
