# Level 9.17.7 — FBE / HIDL

## Functional path preserved

1. Trustonic bootstrap (`tokyopro_tee_controller`)
2. KM HIDL `android.hardware.keymaster@4.0-service.trustonic`
3. `de_hidl_unwrap` (begin → upgradeKey+APPLICATION_ID → update/finish → keyring logon)
4. `tokyopro_fbe_unlock.sh` (system DE → user0 DE → user0 CE → `/sdcard` bind)

## Changes vs 9.17.6

| Antes | Depois |
|-------|--------|
| Late DE: 3× `Decrypt DE` (up to ~20s each) → HIDL | Late DE: **HIDL direto** se `tokyopro.keystore2!=1` |
| Early `Decrypt_FBE_DE` tentava Decrypt_DE | Early: defer imediato ao HIDL (return true p/ Setup_Data_Media) |
| CE sem lock OK | Mantido (stretching `nopassword`) |
| CE com PIN/pattern | **NOT TESTED / INCONCLUSIVE** |

## PLATFORM_SECURITY_PATCH=2099-12-31

Maintained (workaround TWRP). Causes `KEY REQUIRES UPGRADE`; `upgradeKey`+`APPLICATION ID` remains mandatory. No change at this level.

## CE com credencial real

No `gatekeeper.*.key` / `spblob' on the current device. Gatekeeper/SP Flow ** Not exercised**.

Status: **NOT TESTED** — requires a lock test device and insertion of the credentials into the UI.
