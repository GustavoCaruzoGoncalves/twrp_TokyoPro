# Level 9.17.7 — keystore2

## Sintoma (9.17.6)

`init.svc.keystore2=restarting` em loop. `Decrypt_DE` via Vold falha/timeout.

## Causa

Stack AOSP KeyMint/`keystore2` **não é ABI-equivalente** às libs Trustonic KM4 (`libkeymaster_messages` / PureSoft). Colocar libs AOSP em `/vendor` quebra o HAL Trustonic.

## Decisão arquitetural: Alternativa B

**Desativar `keystore2` na recovery.** Manter Keymaster HIDL Trustonic + `de_hidl_unwrap`.

Justificativa:

- Alt A (consertar keystore2) exigiria stack KeyMint compatível com Trustonic — fora do escopo Android 10 / Kinibi KM4 deste aparelho.
- HIDL já comprova unwrap DE/CE sem lock.
- Serviço crash-loopando só gera ruído e atrasos.

## Implementação

1. Overlay `recovery/root/system/etc/init/keystore2.rc` → serviço `disabled` + `/system/bin/true`
2. Patch fonte `system/security/keystore2/keystore2.rc` (mesmo conteúdo stub)
3. `init.recovery.tokyopro_l9177.rc` para `stop` se ainda subir
4. `tokyopro.keystore2=0` por default
5. Late DE só tenta `Decrypt_DE` se `tokyopro.keystore2=1`

## Critério

| Item | Host | HW |
|------|------|-----|
| Sem start keystore2 no ramdisk | PASS | NOT TESTED |
| Sem crash-loop | — | NOT TESTED |
| KM HIDL + FBE intactos | código | NOT TESTED |
