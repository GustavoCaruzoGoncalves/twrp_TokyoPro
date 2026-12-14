# NEXT-HARDWARE-TEST — Expects explicit authorisation

## DO NOT perform automatically

### Prerequisites
1. Written permission for 9.18.1 flash ** Fastboot boot.
2. Stock recovery + rollback script ready.
3. Confirm PIN/Trustonic baseline still valid.

### Proposed plan (when authorised)
1. fastboot boot 9.18.1 (preferable to permanent flash).
2. Smoke: GUI, touch, ADB, MTP, exclusive-open, reconnect.
3. Crypto props: report Honestly.
4. List partitions; **No**full userdata backup in the first pass.
5. Selective backup boot (for /sdcard) + verify SHA — only if authorised.
6. ZIP TEST-ONLY via Install — only if authorized (package does not write partitions).
7. Sideload TEST-ONLY — only if authorised.
8. **Nunca** nesta ronda: GSI flash, Format Data, persist write, FBE convert.
9. Rollback stock + `POST-*-ROLBACK-PIN' checklist.

### Explicitly out of scope until new mission
- Instalar GSI Android 17
- Tratar GSI ZIP como instalador TWRP
- Unlock FBE / CE
