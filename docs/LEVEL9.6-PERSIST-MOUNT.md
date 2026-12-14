# Level 9.6 — Mounting persist (read only)

## Identification

| Campo | Valor |
|-------|-------|
| GPT / by-name | `/dev/block/by-name/persist` |
| Physical origin | `/dev/block/mmcblk0p22` |
| Filesystem | ext4 |
| Mounting point | `/mnt/vendor/persist` |
| Options | `ro,nosuid,nodev,noexec,noatime` (+ seclabel kernel) |

## Script

`recovery/root/system/bin/tokyopro_persist_mount.sh`  
Service init oneshot: `tokyopro persist mount` (before any Trustonic).

Policy:

- Failed if block does not exist.
- Falha se mount ext4 RO falhar.
- Wrong tmpfs/mount refusal (no silent fallback).
- Requires `mcRegistry/Store 1.tf` and `backup/00000000. authtokcont`**original**.
- Gate de tamanho: Store **18432**, authtok **152** (EYDYTOAQAYLROBWO / L9.5).
- Probe `touch` must fail (RO).
- Success → `tokyopro.persist.ready=1`.

## Evidence in device (no flash L9.6)

Log: `logs/level9.6-development/02-persist-ro-device-validation.txt`

```
mount: mmcblk0p22 → /mnt/vendor/persist ext4 ro,...
Store_1.tf bytes=18432 sha256=d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe
authtokcont bytes=152
touch → Read-only file system
umount → L9.4 ambient restored
```

## Known Limitation (RO)

O daemon stock normalmente **escreve** em `Store_1.tf` / auth sob persist RW.  
At this stage the policy**prohibit**RW. If the Trustonic in the L9.6 image fails with ‘EROFS’/writing error, this should be documented in the post-flash authorized runtime — **not** RO protection is removed only to ‘pass’.

## What hasn't been done

- No RW mount
- No chown/chmod/fsck repair on partition
- No files manufactured
