# Status TWRP — TokyoPro

**Updated:** 2026-12-11 (post-restore stock)  
**Policy:** no recovery will be installed without explicit authorization.

## Current state of the apparatus

- **Android stock `v4FBP-0` bootable** (selective restorary completed — `docs/STOCK-RESTORE-EXECUTION.md`).
- **Recovery installed:**TWRP **Level 9-prep**(`5531b619...d65f`) — smoke OK; FBE decrypt still pending.
- Rollback L6 available: `7f5be058...ee7f` (not required so far).
- Entrada recovery: Vol+ + Power ou `fastboot reboot recovery`.

## Rating: continue TWRP or focus Custom ROM?

The TWRP ring-up is sufficiently mature** as a safety net:

- L5 confirmed bootable.
- L6 experimental **installed** and preserved after stock restoration.
- L7/L8 compilados com caminho Trustonic seletivo.

**Recommendation:** keep L6 as emergency recovery; L8 only with flash authorization. Priority now: **Custom ROM** on validated stock baseline.

## Preserved levels

| Level | Artefato | SHA-256 | Estado |
|-------|----------|---------|--------|
| **5** | `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img` | `358e80f1…2f18` | Confirmed, bootable |
| **6** | `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img` | `7f5be058…ee7f` | Experimental, bootable |
| **7** | `builds/experimental/twrp-TokyoPro-20261211-134124-level7-exp.img` | `578be3c5…41f2` | Compiled, not installed |
| **8** | `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img` | `56f58bc9…34af` | Selective Trustonic; TEE services disabled; ** not installed** |
| **9-prep** | `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img` | `5531b619…d65f` | **Instalado**; smoke OK |
| **9.1-exp** | `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` | `18c21881…f17d` | ABI/HIDL; not installed |
| **9.2-exp** | `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img` | `6975c5cf…76d1` | VINTF KM; **not** installed |

No version has been discarded. Rebuilds Mint go to `builds/mint-repro/`.

## Level 8 (summary)

- Trustonic stock v4FBP-0 seletivo no ramdisk.
- `mcDriverDaemon`, keymaster 4.0, gatekeeper, tee/teeregistry**disabled** by default.
- FBE L6/L7 flags preserved.
- Detalhes: `docs/LEVEL8-STATUS.md`.

## Build no Mint

- Device tree: `~/android/twrp TokyoPro` → sync for `device/TCL/TokyoPro` in tree `~/android/twrp-src`.
- Script: `scripts/build-recovery-mint.sh`.
- Manifest: `minimal-manifest-twrp` branch `twrp-12.1`.

## TWRP completion (2026-12-11)

- Strategy L6 + Trustonic L8 → L9 **approved**
- **L9-prep installed and validated (smoke):**
  `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img` · SHA `5531b619…d65f`  
  Reports:`docs/LEVEL9-PREP-STATUS. md`, `docs/LEVEL9-HARDWARE-VALIDATION. md`
- Docs: roadmap, feature matrix, hardware tests, Trustonic integration

## Level 9.1 (experimental, ** not** installed)

- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img`  
- SHA-256: `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d`  
- Report: `docs/LEVEL9.1-STATUS. md` /`docs/LEVEL9.1-Final-VALIDATION. md`

## Level 9.2 (experimental, ** not** installed)

- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
- SHA-256: `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
- VINTF Keymaster 4.0 (descoberta real) + init `interface` + start `on fs`  
- Docs: `LEVEL9.2-STATUS.md`, `LEVEL9.2-VINTF-INTEGRATION.md`, `LEVEL9.2-KEYMASTER-DISCOVERY.md`, `LEVEL9.2-RPMB-DIAGNOSTIC.md`

## Next (TWRP)

1. Authorization for flash L9.2 (recovery only).  
2. Confirm `keymaster ver` via VINTF + HAL; RPMB RO; fscrypt (without wipe).
3. MicroSD/OTG with physical media.
