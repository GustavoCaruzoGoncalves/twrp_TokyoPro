# TWRP — TECTOY ON TokyoPro (5029Y)

Device tree and documentation for **TeamWin Recovery Project 3.7.1_12** on **TECTOY ON / Alcatel TokyoPro 5029Y** (MediaTek **MT6765** / `k62v1_64_bsp`).

| Field | Value |
|-------|-------|
| Reference stock firmware | **v4FBP-0** (Android 10 / API 29) |
| Latest validated FULL-DEV recovery | **9.18.1** |
| SHA-256 (9.18.1) | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| 9.18.x line status | **Frozen** (2026-12-14) |
| Recovery on device after validation | **Stock** `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| `POST-9.18.1-ROLLBACK-PIN` | **PASS** |

## Goal

Build a usable, **safe** recovery for this device: GUI, ADB, MTP, controlled install, and backup — **without** compromising Trustonic/TEE or persist, and without inventing FBE/GSI support.

Current project priority outside this tree: **kernel 4.19** and a **custom ROM**. TWRP remains frozen infrastructure until an explicit new request.

## Hardware-validated

- Recovery flash + SHA readback (`mmcblk0p4` via ADB + `dd`)
- Boot, GUI, touch, ADB
- Persist **read-only**
- MTP: listing, both-direction transfers, SHA-256 integrity, reconnect, exclusive-open (`reusing fd`)
- **boot** partition image backup (**no** restore)
- ADB Sideload with **TEST-ONLY** package
- Rollback to stock recovery + Magisk 28.1 + Trustonic/Keymaster/Gatekeeper + TEE HALTED=0 + PIN

Details: [`docs/HARDWARE-VALIDATION.md`](docs/HARDWARE-VALIDATION.md)

## Limitations (do not omit)

| Item | Class |
|------|--------|
| FBE unlock / CE | **NOT SUPPORTED** |
| Crypto UI “UNENCRYPTED” | **PARTIAL** (`DETECTION_ERROR` from props vs markers) |
| ZIP Install (file path) | **PARTIAL** |
| Physical restore | **NOT TESTED** in authorized sessions |
| Production ROM sideload | **NOT TESTED** |
| Android 17 GSI boot | **NOT SUPPORTED** |
| `fastboot boot` recovery | **NOT SUPPORTED** in this flow |

See [`docs/KNOWN-LIMITATIONS.md`](docs/KNOWN-LIMITATIONS.md)

## Build (summary)

Intended for **minimal-manifest TWRP 12.1** / `omni_TokyoPro-eng`.

```bash
export ALLOW_MISSING_DEPENDENCIES=true
# Place this device tree at device/TCL/TokyoPro inside the TWRP source
source build/envsetup.sh
lunch omni_TokyoPro-eng
mka recoveryimage
```

Helper script: `twrp-build.sh` (requires a full TWRP source tree).

`.img` files are **not** in Git — see [`builds/IMMUTABLE-IMAGE-MANIFEST.md`](builds/IMMUTABLE-IMAGE-MANIFEST.md).

## Tests

- Offline / HOST: `logs/twrp-full-dev/9.18.x/tests/` and `tests/` (do not treat as HW)
- Hardware: [`docs/HARDWARE-VALIDATION-9.18.1.md`](docs/HARDWARE-VALIDATION-9.18.1.md) and `logs/twrp-full-dev/`

**Do not** flash without authorization; after any experimental session, restore stock and validate PIN.

## Documentation

| Doc | Contents |
|------|----------|
| [`docs/PROJECT-STATUS.md`](docs/PROJECT-STATUS.md) | Final status / freeze |
| [`docs/TWRP-9.18.1-BASELINE.md`](docs/TWRP-9.18.1-BASELINE.md) | Device/recovery baseline |
| [`docs/REFERENCE-REPOSITORY-ANALYSIS.md`](docs/REFERENCE-REPOSITORY-ANALYSIS.md) | Comparison with public 5029Y tree |
| [`docs/GIT-MIGRATION-AND-PROGRESS.md`](docs/GIT-MIGRATION-AND-PROGRESS.md) | Git migration and progress |
| [`docs/RESUMPTION-ROADMAP.md`](docs/RESUMPTION-ROADMAP.md) | How to resume TWRP later |

## Acknowledgments and references

- [TeamWin / TWRP](https://twrp.me/)
- Device tree generator (SebaUbuntu) — SPDX Apache-2.0
- Public work by **Ivan Meštrović** in [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-) — useful as an early boot reference for 5029Y; **does not imply collaboration or endorsement**. Analysis: `docs/REFERENCE-REPOSITORY-ANALYSIS.md`
- XDA community / MediaTek Treble documentation

## License

Generator-inherited files: Apache-2.0 where headers say so. TokyoPro-specific docs and patches: see individual headers.
EOF

