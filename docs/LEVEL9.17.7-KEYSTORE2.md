# Level 9.17.7 — keystore2

## Sintoma (9.17.6)

`init.svc.keystore2=restarting` em loop. `Decrypt_DE` via Vold falha/timeout.

## Causa

Stack AOSP KeyMint/`keystore2`**is not ABI-equivalent** to libs Trustonic KM4 (`libkeymaster messages` / PureSoft). Place AOSP libs in `/windor` breaks the HAL Trustonic.

## Architectural decision: Alternative B

**Desativar `keystore2` na recovery.** Manter Keymaster HIDL Trustonic + `de_hidl_unwrap`.

Justificativa:

- Alt A (fix keystore2) would require Trustonic compatible KeyMint stack — outside the Android 10 / Kinibi KM4 scope of this device.
- HIDL already proves unwrap DE/CE without lock.
- Crash-looping service only generates noise and delays.

## Implementation

1. Overlay `recovery/root/system/etc/init/keystore2. rc` → service `disabled` + `/system/bin/true`
2. Patch source `system/security/keystore2/keystore2.rc` (even stub content)
3. `init.recovery.tokyopro_l9177.rc` para `stop` se ainda subir
4. `tokyopro.keystore2=0` por default
5. Late DE only tries `Decrypt DE` if `tokyopro. keystore2=1`

## Criteria

| Item | Host | HW |
|------|------|-----|
| Sem start keystore2 no ramdisk | PASS | NOT TESTED |
| Sem crash-loop | — | NOT TESTED |
| KM HIDL + FBE intactos | code | NOT TESTED |
