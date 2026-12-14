# Partition layout — TokyoPro / 5029Y

## Local evidence (fastbootd)

Ver `docs/device-inventory.md` e `logs/fastboot-getvar-all-*.txt`.

Operational summary:

1. **It is not A/B** (`slot-count: 0`).
2. Uses super / dynamic partitions** (`system`, `vendor`, `odm` logics).
3. ==References====External links==
4. **It does not publish** `recovery' in fastbootd, but legacy fstab and `k62v1 64 bsp' scatters include `recovery`/`recovery2`.

## Expected Layout (marker k62v1 64 bsp / MT6765)

Based on public project scatter `k62v1 64 bsp` (Alcatel/TCL 5029):

| Partition | Typical size | Notas |
|---|---:|---|
| preloader | 0x40000 | EMMC_BOOT1 — **nunca flashar sem necessidade** |
| boot_para | 0x100000 | |
| **recovery** | **0x2000000** | Alvo principal de TWRP |
| para | 0x80000 | misc |
| lk / lk2 | 0x100000 | Little Kernel — Critical |
| **boot** | **0x2000000** | Kernel + ramdisk Android |
| tee1 / tee2 | ~0x500000 | TrustZone — not playing** |
| super | variable | dynamic partitions |
| userdata | restante | F2FS + FBE no fstab legado |

Absolute addresses of the reference scatter ** should not be used blind** without confirming with a GPT dump of the physical device.

## Implications for TWRP

- Recommended target flash: partition **`recovery`** (32 MiB), not 'boot'.
- 'boot2' **No** is proven substitute for recovery in this model.
- Physical Dump 2026-12-11: **`recovery`  Prefer to flash only 'recovery' and preserve 'recovery2' stock.
- In current fastbootd, 'fastboot flash recovery' may fail by unexposed partition; use **LK fastboot** (`is-userspace: no`).
- Physical backup: `artifacts/device dump 20261211-124527/` (see `docs/permanent-install-authorization.md`).

## Repository legacy fstab volumes

O `recovery.fstab` atual veio de `fstab.in.mt6765` MediaTek e lista:

- logical: system, vendor, product, odm
- userdata F2FS + `fileencryption=aes-256-xts`
- metadata em `md_udc`
- ‘tctpersist’ (TCL specific)
- recovery / recovery2 / boot / boot2 / dtbo / vbmeta*

It needs to be revalidated against real GPT after dump.
