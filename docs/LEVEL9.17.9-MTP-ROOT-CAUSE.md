# Level 9.17.9 — MTP root cause

## Sintoma (9.17.8 hardware)

- Host (Dolphin/GVFS): pastas `D4cVSqicJjpgUIr3V+ngfA`, etc.
- `adb shell ls /sdcard` e `/data/media/0`: DCIM, Download, Pictures, …

FBE contents `aes-256-xts`, files `aes-256-cts:v2`. The EC unlock** works**; the MTP index does not.

## Sequence in `/tmp/recovery.log` (9.17.8)

1. `Starting MTP` / `add storage … '/data/media/0'`
2. Depois: HIDL FBE unlock → `user0 CE OK` → `sdcard: bind OK`
3. `E:[MTP] error opening '/data/media/0/D4cVSqic…'`

MTP lists before** EC keys; the DB object gets ciphertext. `ls` site after unlock uses fscrypt with key → plaintext.

## Prova

Manual reboot of MTP (or USB cycle) → host starts listing real names. Soon storage needs to be reconstructed** post-CE, not unlock itself.

## What's not the cause

- Falha de decrypt CE/DE
- Bind `/sdcard` incorrect after 917.8
- SELinux (permissive)
- keystore2 (already disabled)
