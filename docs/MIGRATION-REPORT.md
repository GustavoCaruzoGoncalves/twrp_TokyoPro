# Migration Report — Windows/WSL2 → Linux Mint

**Date:** 2026-12-11  
**Objective:** Native Mint (ext4) as main environment. No flash, no erase source.

## Sources

| Origin Windows/WSL | Mint mount | Native Destination |
|---|---|---|
| `C:\Users\...\Documents\twrp_TokyoPro` | `/media/gustavo/WindowsC/.../twrp_TokyoPro` | `~/android/twrp_TokyoPro` |
| `D:\TWRP-TokyoPro\firmware_stock\5029Y-...` | `/media/gustavo/SSD NVME/TWRP-TokyoPro/firmware_stock/...` | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| `D:\TWRP-TokyoPro\backups\` | `.../backups/` | `~/android/device_dumps` |
| `\\wsl$\Ubuntu\home\twrp\android` | VHDX at `AppData/Local/wsl/.../ext4.vhdx` (50 GiB) | Fresh Sync on `~/android/twrp-src` (+ copy VHDX if needed) |

## What has been migrated

| Item | Status |
|------|--------|
| Full Git Repository (`.git`, branches, working tree) | Copied via `rsync -aH` |
| Branch `develop/twrp-bringup` @ `ff6a904` | Preserved |
| Uncommitted changes (~120 dirty entries) | Preserved — without** reset/clean/destructive checkout |
| Builds Level 5–8 | In `builds/` / `builds/experimental/` |
| Docs, scripts, artifacts, recovery tree | Preserved |
| Firmware FOTA 31 files / ~5,01 GiB | Copied and validated |
| Backup `TokyoPro_20261211-124527` | Copied and validated |
| Ambiente Windows/WSL/NTFS | **Intact** (not deleted) |

## Git (post-migration)

```
HEAD: ff6a90404a29779c65af715e4885f84f73d21101
branch: develop/twrp-bringup
branches: develop/twrp-bringup, main, origin/main
tags: (nenhuma)
dirty: sim (modificados + untracked: docs, builds, scripts, Trustonic Level 8, …)
```

No commit or push was made in this migration.

## Firmware

- Path Mint: `~/firmware/5029Y-GB7TBRF2_4FBPTYP0`
- Manifesto independente: `~/android/logs/firmware-SHA256SUMS-mint-20261211.txt`
- Comparison with `SHA256SUMS.txt` (UTF-16): **18/19 OK**; single mismatch: `manifest.json` (JSON, not image)
- Cross-check docs: boot/recovery/vendor/system/product/oem **OK**
- Level 8 img: SHA `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` **OK**

## Android Tree TWRP

- Partial tree in 'D:\...\android' (~1,5 GiB) ** Not used as build base.
- Policy: `repo sync` cleaned in `~/android/twrp-src` (ext4).
- VHDX WSL: copy/repair in workspace Mint when necessary; original not preferably changed.

## Scripts adaptados

- `twrp-build.sh` → paths Mint (`~/android/twrp-src`, output `builds/mint-repro/`)
- `scripts/build-recovery-mint.sh` → build nativo sem sobrescrever L5–L8
- `scripts/setup-mint-build-env.sh` → bootstrap apt + env
- `scripts/validate-firmware-mint.sh` → integridade SHA-256
- `~/android/env-tokyopro.sh` → environment variables

## Migration trends

1. Reopen Cursor in `~/android/twrp TokyoPro` (ext4 canonical workspace).
2. Concluir `repo sync` + rebuild Level 8 em `builds/mint-repro/`.
3. Extract from VHDX WSL only useful artifacts (`out/`, logs) if not yet covered by sync.
4. Keep NTFS as cold storage until complete rebuild validation.

## Success criterion (state)

| Criteria | Estado |
|----------|--------|
| Workspace em ext4 | Sim |
| Git + dirty preserved | Sim |
| Full Firmware + hashes | Sim |
| Host dependencies | Sim |
| Rebuild TWRP no Mint | **OK** — `builds/mint-repro/…level8-mint-repro.img` (12:43, 32 MiB) |
| Flash | **Not executed** (correct) |

## Rebuild Mint vs Level 8

| | Level 8 original | Mint repro |
|--|--|--|
| Tamanho | 33554432 | 33554432 |
| SHA-256 | `56f58bc9…34af` | `e8e03f06…19d6` |
| bootimg/cmdline | identical in `file(1)` | idem |
| Flash | no | no |

Different hash is expected (clean sync + different host + no ccache). Original preserved.
