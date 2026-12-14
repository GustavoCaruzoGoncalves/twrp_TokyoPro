# Level 9.14 — Persist RW + restore da recovery

## User hypothesis (confirmed)

> Toda vez que vai pro stock, restaura o recovery original.

| Evidence | Detalhe |
|-----------|---------|
| Empirical | Flash L9.12 → `fastboot reboot` → Android → `adb reboot recovery` → **recovery stock** |
| Stock | `init.svc.flash recovery` present (L9.8 inventory) — AOSP service `install-recovery` /applypatch |
| `recovery2` | There is (`mmcblk0p5`); **not recorded (without auth) |

* * Operational rule: ** After flash TWRP, **ever**boot Android before entering recovery.

## Method that works (LK)

```
fastboot reboot bootloader          # se estiver em fastbootd
fastboot flash recovery L9.12. img # just recover
Fastboot reboot-recovery # WITH HIFEN - OKAY ON THIS LK
# NO: fastboot rebound (space) — unknown command
# NO: fastboot reboot → Android
```

## Pre-RW backup (host, preserved)

`logs/level9.14-rw-initialization/evidence-pre-rw/`

| File | SHA-256 |
|---------|---------|
| Store (pre) | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| authtok | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

## Valid TWRP session ('reboot-recovery`)

- `ro.twrp.tokyopro.level=9.12-exp`, uptime ~12–16s  
- Race-stop + remount RW `mmcblk0p22` → **MOUNT_RW_PHYSICAL_OK**  
- However SWd had already run in RO to ~5.7s (ADB only ~11s)

## Race Limitation

| t | Evento |
|--:|--------|
| ~2.5s | persist mount RO + ready=1 |
| ~4.7s | admin_open / Trustonic |
| ~5.7s | Mounting → corrupted → **Formatting → failed** (ainda RO) |
| ~11s | ADB Available — Too Late |
| ~15s | remount RW + restart — already stuck TEE / D-state |

Without code change, **not** it is possible to remount RW before the first format.
