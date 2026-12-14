# Level 9.17 — STH2 persistence

## Sintoma (L9.16)

Every boot TWRP: `Mounting partition 1` → `[STH2] WARNING Partition 1 is corrupted` → `Partition 1 successively formatted`.
TEE/KM/RPMB PASS after format; Rewritten store (hashes/size 4096↔18432).

## Causa raiz

`mcDriverDaemon' on 9.15.3 ==References====External links==

Live evidence (recovery 915.3, serial EYDYTOAQAYLROBWO):

```
# /proc/<pid>/environ do mobicore — SEM MC_AUTH_TOKEN_PATH
ANDROID_DATA=/data
…
PATH=/sbin:/system/bin
```

Stock `tee.rc` (v4FBP-0):

```
export MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup
```

Without AuthToken, Secure World** does not authenticate** `Store 1. tf` existing → treats as corrupted → format.
Formatting “successfully” **No**imlies recognisable persistence on the next boot.

Not (as primary cause):

- path `--P1' wrong (equal to stock);
- absence of `Store 1.tf` / `authtokcont` on disk;
- lake of isolated sync;
- need to change `-r` (already validated on 9.15.3).

## Minimum correction (9.17-exp)

In `init.recovery. trustonic.rc`, service `mobicore`:

```
setenv MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup
```

Without changing `--P1` or the minimum list `-r` (020f+0512).

## Success criterion

| Boot | Esperado |
|------|----------|
| 1st after fix (if invalid store p/ auth) | format **SWd still rejects |
| Boots seguintes | `Partition 1 successfully mounted` **ou** mount sem `successfully formatted` |
| Store SHA | stable between boots 2↔3 (or only changes without msg format) |
