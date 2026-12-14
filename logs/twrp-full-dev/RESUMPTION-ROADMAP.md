# RESUMPTION ROADMAP — resume TWRP TokyoPro

The **9.18.x line is frozen**. Resume only with an **explicit request**.

## Before any flash

1. Read `PROJECT-STATUS.md`, `KNOWN-LIMITATIONS.md`, `ARTIFACT-INVENTORY.md`  
2. Verify immutable image hashes  
3. Confirm device on stock + PIN + TEE  
4. Obtain written authorization from the owner  

## Future work candidates (do not start now)

| Suggested priority | Topic | Notes |
|---------------------|------|-------|
| P0 | Crypto honesty → `UNENCRYPTED` | `ro.crypto.state` props vs markers; do not fake FBE |
| P1 | USB-stable ZIP Install path | `twrp install` without flipping to sideload |
| P1 | Backup UI (`twrp backup`) | Without dropping ADB; TokyoPro restore gates |
| P2 | Sideload with a real package | Only with an authorized own ZIP — never GSI-as-installer |
| P3 | FBE | Remains NOT SUPPORTED until a dedicated mission |
| — | GSI 17 | Remains NOT SUPPORTED for boot |

## Do not mix with kernel/ROM

Current project priority: **kernel 4.19** and **custom ROM**.  
TWRP changes only when they are a documented blocker for install/recovery.

## Minimum regression checklist (next TWRP session)

- [ ] Stock preflight + TEE + Magisk  
- [ ] Flash candidate + readback  
- [ ] GUI / Touch / ADB / MTP / Persist RO  
- [ ] Honest crypto props  
- [ ] Stock rollback + readback  
- [ ] `POST-*-ROLLBACK-PIN: PASS`  

## Context pointers

Latest HW report: `docs/HARDWARE-VALIDATION-9.18.1.md`  
Latest image SHA: `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16`
EOF

