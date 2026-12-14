# Level 9.6 — Persist runtime

## Montagem efetiva

```
/dev/block/mmcblk0p22 on /mnt/vendor/persist type ext4 (ro,seclabel,nosuid,nodev,noexec,noatime,data=ordered)
```

| Campo | Valor |
|-------|-------|
| by-name | `/dev/block/by-name/persist` → `mmcblk0p22` |
| FS | ext4 |
| `ro` presente / `rw` ausente | sim / sim |
| tmpfs no MP | não |
| `tokyopro.persist.ready` | **1** |
| source | `/dev/block/mmcblk0p22` |
| opts prop | `ro,ext4` |

## Ficheiros originais

| Ficheiro | Bytes | SHA-256 |
|----------|------:|---------|
| `mcRegistry/Store_1.tf` | 18432 | `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` |
| `backup/00000000.authtokcont` | 152 | (tamanho OK; hash completo não exigido no gate) |

Props: `store_bytes=18432`, `auth_bytes=152`, `store_sha256=d63acfae…`.

## Proteção escrita

```
touch /mnt/vendor/persist/.write_probe → Read-only file system
```

Nenhuma alteração a Store/authtok. TWRP fstab `/persist` “Unable to mount” é o mountpoint **diferente** (`/persist`), não conflita com `/mnt/vendor/persist`.

## Ordem

`ro.boottime.tokyopro_persist_mount` ≈ 2.52s **antes** de `tokyopro_trustonic_start` ≈ 2.92s e `mobicore` ≈ 4.48s.

Log: `logs/level9.6-flash-20261211/12-auto-trustonic.txt`
