# RECOVERY BASELINE — TokyoPro (frozen)

## Device (expected / confirmed 2026-12-14)

| Field | Value |
|-------|-------|
| Model | TECTOY_5029Y |
| Device | TokyoPro |
| SoC | MT6765 |
| Firmware | v4FBP-0 |
| Android | 10 (API 29) |
| Installed recovery | **stock** |
| Recovery SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Recovery partition | `mmcblk0p4` / 33554432 bytes |
| Magisk | 28.1 |
| Module | `tokyopro_tee_fix` |
| TEE | HALTED = 0; Mobicore / Trustonic KM / Gatekeeper OK |
| PIN | `POST-9.18.1-ROLLBACK-PIN: PASS` |
| Userdata crypto (baseline) | Physically mountable without active FBE; props may contradict |

## Validated TWRP flash procedure

1. ADB on Android (root/su)  
2. Push 32 MiB image  
3. `dd` → `/dev/block/by-name/recovery` only  
4. Readback + SHA-256  
5. `adb reboot recovery`  
6. **Mandatory rollback** to stock at end of session  

`fastboot boot`: **NOT SUPPORTED** in this flow.

## TWRP reference baselines (latest complete HW)

- **9.17.13** — MTP-FULL-PASS + rollback PIN  
- **9.18.1** — boot backup + sideload TEST-ONLY + MTP + rollback PIN  

Both images remain in the inventory; the device stays on **stock**.
EOF

