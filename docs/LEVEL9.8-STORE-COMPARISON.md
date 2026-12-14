# Level 9.8 — Store 1.tf comparison

## Reference Hashes (RO under TWRP, pre-L9.8)

`d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` (18432 B)

## Stock live

**Not obtained** — shell without permission; `adb root` locked on user build.

## Post-stock attempt ('logs/.../09-store-ro-via-recovery. txt`)

‘adb reboot recovery’ → **not** entered TWRP L9.6 (`ro.twrp.tokyopro.level' empty).
After ~3 min the ADB returned in **Android stock** with persist **RW**; shell without permission → `sha256sum` from Store **absent** (`CHANGED OR MISSING` = not measured).
Store RO Reading after Stock Boot ** not completed (precise TWRP L9.6 recovery-only).

## Partial conclusion

- There is no proof at this stage that the Store** changed** or ** did not change** during the stock boot.
- Missing date: Store hash RO immediately after stock boot (via TWRP/root authorized, unwritten).
