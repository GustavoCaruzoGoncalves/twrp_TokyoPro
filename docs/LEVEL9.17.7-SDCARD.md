# Level 9.17.7 — /sdcard

## Causa raiz

1. `Setup_Data_Media()` configura `Symlink_Path=/data/media/0` e `Symlink_Mount_Point=/sdcard`.
2. ‘Mount()’ only does ‘MS BIND’ if ‘/date’ ** is mounted (`Is Mounted()` early-return).
3. Unlock FBE HIDL is **late** (after TEE). When CE becomes readable, `/date` is already mounted → bind de `/sdcard` never occurs.
4. Result 9.17.6: `/date/media/0` OK, `/sdcard` empty rootfs directory.

Prova manual (auditoria): `mount --bind /data/media/0 /sdcard` listou DCIM imediatamente.

## Correction

`tokyopro fbe unlock.sh` → `expose sdcard()` after EC/DE OK:

```sh
mount --bind /data/media/0 /sdcard
setprop tokyopro.fbe.sdcard 1
```

`twrp.cpp` late path also calls `date-> Bind Mount(false)` after HIDL.

## PASS criterion (after flash)

```bash
ls /data/media/0
ls /sdcard                 # deve espelhar media/0
# disposable writing:
echo test > /sdcard/TWRP/.tokyopro_sdcard_probe
cat /data/media/0/TWRP/.tokyopro_sdcard_probe
rm /sdcard/TWRP/.tokyopro_sdcard_probe
```

| Ambiente | Result |
|----------|-----------|
| Host (code + ramdisk) | PASS (script presente) |
| Hardware 9.17.7 | **NOT TESTED** (sem flash) |
