#!/system/bin/sh
mount | grep odm
mount | grep vendor
echo === ODM FIND ===
find /tmp/odm_ro -type f 2>/dev/null | head -n 200
echo === ODM KEYWORDS ===
find /tmp/odm_ro 2>/dev/null | grep -iE 'trustonic|mobicore|mcDriver|keymaster|gatekeeper|McClient|kmsetkey|tee' | head -n 100
echo === VENDOR RETRY ===
mkdir -p /tmp/vendor_ro /tmp/system_ro
umount /tmp/vendor_ro 2>/dev/null
umount /tmp/system_ro 2>/dev/null
mount -t ext4 -o ro,noload /dev/block/dm-2 /tmp/vendor_ro
echo vendor_ext4=$?
mount -t erofs /dev/block/dm-2 /tmp/vendor_ro
echo vendor_erofs=$?
ls /tmp/vendor_ro | head
mount -t ext4 -o ro,noload /dev/block/dm-1 /tmp/system_ro
echo system_ext4=$?
ls /tmp/system_ro | head
echo === DM TABLE ===
cat /sys/block/dm-0/dm/name 2>/dev/null
cat /sys/block/dm-1/dm/name 2>/dev/null
cat /sys/block/dm-2/dm/name 2>/dev/null
cat /sys/block/dm-2/size 2>/dev/null
