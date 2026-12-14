# DEVICE-TEST-REPORT — TWRP 9.18.1-FULL-DEV

**Date:** 2026-12-14  
**Device:** TECTOY_5029Y / TokyoPro / MT6765  
**Serial:** EYDYTOAQAYLROBWO  
**Evidence:** `logs/twrp-full-dev/9.18.1/device-test/`

---

## Executive summary

| Area | Result |
|------|-----------|
| Preflight LIVE | **PASS** |
| Flash + readback 9.18.1 | **PASS** |
| Boot / GUI / Touch / ADB | **PASS** |
| Persist RO | **PASS** |
| Crypto state | **PARTIAL** — `DETECTION_ERROR` (data mounted without FBE; `ro.crypto.state=encrypted` props contradict) |
| Exclusive-open MTP | **PASS** (`reusing fd=29`) |
| MTP listing / H2D / D2H / reconnect / hashes | **PASS** |
| Physical boot backup (dd image) | **PASS** (no restore) |
| ZIP Installer via ADB Sideload (TEST-ONLY) | **PASS** (`VALIDATION_PASS`, `ABI_OK=arm64-v8a`) |
| ZIP Installer via `twrp install` (file) | **PARTIAL** — USB/gadget flapped to sideload; mechanism already validated via sideload |
| ADB Sideload | **PASS** (TEST-ONLY only) |
| Physical recovery | **NOT TESTED** (forbidden) |
| GSI / ROM / wipe / FBE | **NOT SUPPORTED** / not executed |
| Rollback Stock | **PASS** |
| Android / Magisk / Trustonic / TEE | **PASS** |
| ‘POST-9.18.1-ROLBACK-PIN’ | **PASS** (confirmed by the user at 9.18.x freeze) |

---

## 1. Preflight LIVE

| Item | Result |
|------|-----------|
| Modelo | `TECTOY_5029Y` |
| Firmware | `v4FBP-0` |
| `boot_completed` | `1` |
| Pre-flash Recovery | `b3d2457f…` (stock) |
| `mmcblk0p4` | 33554432 |
| Magisk | 28.1 |
| Module | `tokyopro_tee_fix` |
| Mobicore / Keymaster / Gatekeeper / tee | running |
| TEE HALTED | 0 |

---

## 2. Backup stock fresco

| Item | Valor |
|------|-------|
| Path | `device-test/recovery-LIVE-PRE-9.18.1.img` |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |

---

## 3. Candidata

| Item | Valor |
|------|-------|
| Path | `logs/twrp-full-dev/9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img` |
| SHA-256 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Tamanho | 33554432 |
| Runtime version | `3.7.1_12-TokyoPro-level9.18.1-FULL-DEV` |

---

## 4. Recording and readback

Method: ADB push + `dd` → `/dev/block/by-name/recovery` (`mmcblk0p4` only).

| Etapa | SHA-256 |
|-------|---------|
| On-device POST | `c0e0c1a9…` |
| Host readback | `c0e0c1a9…` |

`FLASH_READBACK=PASS`

---

## 5. Boot / GUI / Touch / ADB

| Teste | Result | Evidence |
|-------|-----------|-----------|
| Boot recovery | **PASS** | props 9.18.1 |
| GUI | **PASS** | `Set page: 'main'` / `main2` |
| Touch | **PASS** | `mtk-tpd`, `fts_ts` + `INPUT_PROP_DIRECT` |
| ADB | **PASS** | estado `recovery` |

---

## 6. Persist / Crypto

| Teste | Result |
|-------|-----------|
| Persist RO | **PASS** (`ext4 ro` + touch → Read-only file system) |
| Physical Baseline | userdata f2fs montado; sem `/data/unencrypted/key` |
| `tokyopro.crypto.state` | `DETECTION ERROR` (prop contradiction encrypted vs without marketers) |
| FBE unlock | **NOT SUPPORTED** (`tokyopro_fbe_unlock: REFUSED`) |
| EC PIN screen | not required (coherent with Is Encrypted=0) |

Note: the mission “UNENCRYPTED” criterion was not literally printed; the honest machine reported detection error by `ro.crypto. state=encrypted` in the image props. Data** not** are FBE active.

---

## 7. MTP

| Metric | Result |
|---------|-----------|
| Exclusive-open / reusing fd | **PASS** (fd=29) |
| Host enumeration | **PASS** |
| List | **PASS** |
| Host→Device + SHA-256 | **PASS** |
| Device→Host + SHA-256 | **PASS** |
| Reconnect + ADB preserved | **PASS** |
| ADB + MTP Simultaneous | **PASS** (`mtp,adb`) |

---

## 8. Physical backup

| Item | Valor |
|------|-------|
| Partition | ‘boot’ → ‘mmcblk0p35’ |
| Method | imagem `dd` (32 MiB) |
| Destination | '/date/media/0/TWRP/BACKUPS/.../9181-boot-dd/boot.emmc.win' |
| SHA-256 | `06501dff19fb82e3ea47e6594ed5cac495c8543b8fc658dee0c661172b67b597` |
| Match live boot | **PASS** |
| Restore | **NOT TESTED** (forbidden) |
| persist / userdata / Trustonic | Not included |

`twrp backup` CLI caused USB oscillation; backup validated via equivalent image method.

---

## 9. ZIP Installer (TEST-ONLY)

| Item | Valor |
|------|-------|
| Pacote | `TOKYOPRO-RECOVERY-TEST-ONLY.zip` |
| SHA-256 | `8081f940df34e5d005e53980f43f676862b1a1243aa08041b9df1f56cdf61880` |
| Content | update-binary without writing to partitions |
| Via Sideload | **PASS** — `ABI_OK=arm64-v8a`, `VALIDATION_PASS` |
| Via Install file | ** PARTIAL** — `twrp install` destabilized USB gadget in this session |

It's not ROM installation.

---

## 10. ADB Sideload

| Item | Result |
|------|-----------|
| Pacote | TEST-ONLY only |
| Xfer | `Total xfer: 1.00x`, RC=0 |
| Update-binary execution | **PASS** |
| GSI / ROM | not used |

---

## 11. Rollback Stock

| Item | Valor |
|------|-------|
| Imagem | recovery stock v4FBP-0 |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Readback host | **PASS** |
| 9.18.1 removed from partition | **SIM** |

---

## 12. Android Post-rollback

| Item | Result |
|------|-----------|
| `boot_completed` | `1` |
| Firmware | `v4FBP-0` |
| Magisk | 28.1 |
| `tokyopro_tee_fix` | presente |
| Mobicore / tee / gatekeeperd | running |
| TEE HALTED | 0 |
| Recovery stock hash | **PASS** |
| PIN | **PASS**(`POST-9.18.18.1-ROLBACK-PIN: PASS`) |

---

## Final classification (honesty)

| Recurso | Classe |
|---------|--------|
| Backup | **PARTIAL** (boot PASS image; in restor; UI unstable USB backup) |
| Restore | **NOT TESTED** |
| ZIP Installer | **PARTIAL** (TEST-ONLY sideload PASS; Install path PARTIAL) |
| ADB Sideload | **PASS** (TEST-ONLY) |
| GSI A17 | **NOT SUPPORTED** |
| Treble A17@vendor10 | **NOT SUPPORTED** |
| Trustonic | **PASS** (preserved) |
| FBE unlock | **NOT SUPPORTED** |
| MTP / ADB / GUI | **PASS** |

**Unchangeable preserved.** No ROM/GSI flash. No wipe. No rest. No persist/RPMB writing.

It awaits further authorization for any destructive operation.


---

## Closure

‘POST-9.18.1-ROLBACK-PIN: PASS’

**9.18.x line FROZEN** (2026-12-14). Do not start 9.18.2 / 9.19.0 without an explicit request.
