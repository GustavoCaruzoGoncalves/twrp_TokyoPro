#!/system/bin/sh
mkdir -p /tmp/vendor_ro /tmp/system_ro /tmp/odm_ro
umount /tmp/vendor_ro 2>/dev/null
umount /tmp/system_ro 2>/dev/null
mount | grep dm-
echo === MOUNT VENDOR ===
mount -t ext4 -o ro,noload /dev/block/dm-2 /tmp/vendor_ro
echo rc=\True
ls /tmp/vendor_ro | head -n 30
echo === MOUNT SYSTEM ===
mount -t ext4 -o ro,noload /dev/block/dm-1 /tmp/system_ro
echo rc=\True
ls /tmp/system_ro | head -n 20
echo === FIND TRUSTONIC ON VENDOR ===
find /tmp/vendor_ro -type f 2>/dev/null | grep -iE 'trustonic|mobicore|mcDriver|McClient|keymaster|gatekeeper|kmsetkey|tee@|libMc' | head -n 120
echo === FIND IN SYSTEM ===
find /tmp/system_ro -type f 2>/dev/null | grep -iE 'trustonic|mobicore|mcDriver|McClient|keymaster|gatekeeper|kmsetkey' | head -n 80
echo === ODM MANIFEST TECTOY ===
ls /tmp/odm_ro/etc/vintf | grep -i tecto
grep -iE 'keymaster|gatekeeper|trustonic|tee' /tmp/odm_ro/etc/vintf/manifest_5029Yeu5029ytectoy_dsds.xml 2>/dev/null | head -n 40
