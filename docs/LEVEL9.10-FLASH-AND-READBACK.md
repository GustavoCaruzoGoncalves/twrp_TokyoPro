# Level 9.10 — Flash recovery-only L9.6 + readback + hashes RO

**Date:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO` · modelo `TECTOY_5029Y`  
**Logs:** `logs/level9.10-recovery-flash/`  
* *Authorization:** Exclusive flash in `recovery` (prompt L9.10)

## 1. Images (pre-flash)

| Imagem | Tamanho | SHA-256 | Result |
|--------|--------:|---------|-----------|
| L9.6 `builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img` | 33554432 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` | **MATCH** |
| L9.4 rollback `...LEVEL9.4-exp.img` | 33554432 | `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3` | **MATCH** |

## 2. Physical destination

| Campo | Valor |
|-------|-------|
| Fastboot partition | `recovery` |
| `partition-size:recovery` | `0x2000000` (32 MiB) |
| Block | `/dev/block/by-name/recovery` → **`/dev/block/mmcblk0p4`** |
| Bootloader | LK (`is-userspace: no`), unlocked |

* *Not recorded: ** recovery2, boot, boot2, super, persist, userdata, methadata, RPMB.

## 3. Pre-flash backup

| Method | Result |
|--------|-----------|
| `fastboot fetch` | not supported in this LK |
| `dd` via stock shell | Permission denied (user build) |
| Rollback L9.4 integrity | **sim** (SHA MATCH) |

Recorded limitation; flash continued with rollback available.

## 4. Flash

```
fastboot flash recovery …/LEVEL9.6-exp.img
Sending 'recovery' (32768 KB) OKAY
Writing 'recovery' OKAY
flash_rc=0
```

## 5. Readback

| Campo | Valor |
|-------|-------|
| Method | `dd if=/dev/block/by-name/recovery` (32 MiB) sob TWRP |
| Artefato | `logs/level9.10-recovery-flash/backup/recovery-post-l96-readback.img` |
| SHA-256 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |
| Result | **READBACK_MATCH** |

## 6. Boot TWRP

| Prop | Valor |
|------|-------|
| `ro.twrp.tokyopro.level` | `9.6-exp` |
| `ro.twrp.version` | `3.7.1_12-TokyoPro-level9.6-exp` |
| `ro.product.model` | `TECTOY_5029Y` |
| Confusion with Stock | ** No** (`sys.boot completed` empty; level present) |

## 7. Persist RO

| Campo | Valor |
|-------|-------|
| Physics | `/dev/block/mmcblk0p22` (= `by-name/persist`) |
| Mount | `/mnt/vendor/persist` |
| FS | ext4 |
| Options | `ro,seclabel,nosuid,nodev,noexec,noatime,data=ordered` |
| tmpfs | ** No |
| RW | ** No |

## 8. Hashes RO (L9.10)

Real Paths (not at the root of persist):

| File | Bytes | Owner:Group | Mode | mtime | SHA-256 |
|---------|------:|-------------|------|-------|---------|
| `mcRegistry/Store_1.tf` | 4096 | system:system | 0600 | 2021-12-31 19:49:26 | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| `backup/00000000.authtokcont` | 152 | system:system | 0600 | 2019-12-31 18:07:39 | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

`/mnt/vendor/persist/Store 1.tf` (root) ** does not exist** — file in `mcRegistry/`.

## 9. Comparison

| File | Pre-stock reference (L9.5/9.6 RO) | L9.10 TWRP RO (after stock bootes L9.8/9) | Result |
|---------|-----------------------------------|---------------------------------------------|-----------|
| Store_1.tf | 18432 B · `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` | 4096 B · `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` | **MISMATCH** |
| authtokcont | 152 B · complete hash not filed on L9.6 gate | 152 B · `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` | Size **MATCH**; incomplete history hash |

* *Stock live SHA:** not available on L9.8 (without root). Interpretation: **Case B** — Store**changed after normal use of Android stock (persist RW + Operational Trustonic). No “correct” files were attempted.

## 10. Rollback

* Not executed. ** L9.6 initialized; readback MATCH; RO collection completed.

## 11. Estado final

| Item | Estado |
|------|--------|
| Recovery | **L9.6** permanece gravada |
| Persist written in this step | ** None** (RO only) |
| RPMB written | **nenhuma** |
| Other partitions | ** Not modified** |
| Userdata / metadata | **intactos** |

## Conclusion

Flash recovery-only + readback OK. Persist physics RO proven. Hashes collected. ‘Store 1.tf’ differs from the pre-stock reference (size and SHA), consistent with legitimate writing of Trustonic in stock — reinforces L9.8 (RO no TWRP vs RW in stock), without authorization for RW/writing experiments.
