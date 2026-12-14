# Level 9.9 — Store_1.tf / authtokcont hash validation

* ==References====External links==
**Date:** 2026-12-11  
**Logs L9.9 (boot temp):** `logs/level9.9-store-hash-validation/`
**Logs L9.10 (flash + hashes):** `logs/level9.10-recovery-flash/`  
* * Flash report:** [LEVEL9.10-FLASH-AND-READBACK.md](LEVEL9.10-FLASH-AND-READBACK.md)

## Identification

| Campo | Valor |
|-------|-------|
| Serial | `EYDYTOAQAYLROBWO` |
| Modelo | `TECTOY_5029Y` |
| Imagem L9.6 | SHA `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |

## Startup Method

| Tentativa | Result |
|-----------|-----------|
| L9.9 'fastboot boot' | Okay Protocol → **stock**, not TWRP |
| L9.10 'fastboot flash recovery' (authorized) | OKAY + **READBACK_MATCH** → TWRP `9.6-exp` |

## Persist RO (L9.10)

`/dev/block/mmcblk0p22` → `/mnt/vendor/persist` ext4 **'ro,nosuid,nodev,noexec,noatime`** — physical,no tmpfs.

## Hashes TWRP RO

| File | Bytes | SHA-256 |
|---------|------:|---------|
| `mcRegistry/Store_1.tf` | 4096 | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| `backup/00000000.authtokcont` | 152 | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

Note: real path is `mcRegistry/Store 1.tf`, not the root of the persist.

## Comparison

| File | Hash pre-stock reference (L9.5/9.6) | Hash TWRP RO post-stock (L9.10) | Result |
|---------|-------------------------------------|--------------------------------|-----------|
| Store_1.tf | `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` (18432 B) | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` (4096 B) | **MISMATCH** |
| authtokcont | 152 B (full hash not on gate) | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` (152 B) | tamanho MATCH |

**Interpretation (Case B):** Store changed by normal use of Android stock (Trustonic + persist RW). No attempt at correction/recreation.

## Criteria §9

1. TWRP L9.6 comprovada — **sim**  
2. Persist physical RO — ** Yes**
3. Hashes of both files — **yes**
4. Comparison with reference — **yes**
5. Documentation — ** Yes**

## Writing

Flash**just**`recovery`. No persist/RPMB/userdate/metadata/other partitions. Final Recovery: **L9.6** (without rollback).
