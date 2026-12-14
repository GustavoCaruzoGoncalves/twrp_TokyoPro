# Level 9.17.7 — FBE / HIDL

## Caminho funcional preservado

1. Trustonic bootstrap (`tokyopro_tee_controller`)
2. KM HIDL `android.hardware.keymaster@4.0-service.trustonic`
3. `de_hidl_unwrap` (begin → upgradeKey+APPLICATION_ID → update/finish → keyring logon)
4. `tokyopro_fbe_unlock.sh` (system DE → user0 DE → user0 CE → `/sdcard` bind)

## Mudanças vs 9.17.6

| Antes | Depois |
|-------|--------|
| Late DE: 3× `Decrypt_DE` (até ~20s cada) → HIDL | Late DE: **HIDL direto** se `tokyopro.keystore2!=1` |
| Early `Decrypt_FBE_DE` tentava Decrypt_DE | Early: defer imediato ao HIDL (return true p/ Setup_Data_Media) |
| CE sem lock OK | Mantido (stretching `nopassword`) |
| CE com PIN/pattern | **NOT TESTED / INCONCLUSIVE** |

## PLATFORM_SECURITY_PATCH=2099-12-31

Mantido (workaround TWRP). Provoca `KEY_REQUIRES_UPGRADE`; `upgradeKey`+`APPLICATION_ID` continua obrigatório. Sem mudança neste nível.

## CE com credencial real

Sem `gatekeeper.*.key` / `spblob` no aparelho atual. Fluxo Gatekeeper/SP **não exercitado**.

Status: **NOT TESTED** — requer dispositivo de teste com lock e inserção da credencial na UI.
