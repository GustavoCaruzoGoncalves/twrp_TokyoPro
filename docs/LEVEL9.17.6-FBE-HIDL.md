# Level 9.17.6 — FBE via HIDL Keymaster

## Result

Cold-boot **FBE DE+CE unlock works** on TokyoPro (TECTOY_5029Y) without keystore2.

Evidence (auto late-boot path):

- `tokyopro.fbe.de=1` / `tokyopro.fbe.ce=1`
- `/data/system/packages.xml` readable (stock `TECTOY_5029Y` / Android 10)
- `/data/system_de/0/accounts_de.db`, `/data/system_ce/0/accounts_ce.db`
- `/data/media/0/DCIM/Camera`, `/data/user_de/0/<packages>`

STH2 remains mount-without-format (`tokyopro.sth2.mounted=1`, `formatted=0`).

## Root cause (keystore2)

`keystore2` cannot run in recovery:

1. Stock Trustonic ABI `libkeymaster_messages` / `portable` / `puresoft` ≠ AOSP KeyMint stack used by keystore2.
2. Putting AOSP copies in `/vendor/lib64` **breaks** Trustonic KM HAL (`PureSoftKeymasterContext` symbol mismatch).
3. Vold `Keymaster::Keymaster()` used `AServiceManager_waitForService(keystore2)` → hung Decrypt_DE forever.

## Fix

1. Keep **stock** keymaster message libs for Trustonic KM (system+vendor).
2. Fail-fast if keystore2 is absent (`checkService` + `tokyopro.keystore2=0`).
3. `de_hidl_unwrap`: HIDL KM4.0 begin/upgrade/update/finish → install legacy fscrypt `logon` keys.
4. `tokyopro_fbe_unlock.sh` (late DE fallback): system DE → user0 DE → user0 CE.
5. Device currently has **empty/default** CE auth (no lock), so CE unwraps with empty secret.

## Tools

- `/system/bin/de_hidl_unwrap [keydir] [policy_dir]`
- `/system/bin/tokyopro_fbe_unlock.sh`
- `/system/bin/km_hidl_probe`

## Image

`builds/experimental/twrp-TokyoPro-LEVEL9.17.6-exp.img`

## Limits

- CE with a real lock screen PIN/pattern still needs Gatekeeper/SP path (not exercised here).
- Kernel lacks `FS_IOC_ADD_ENCRYPTION_KEY`; install uses legacy keyring (works on this f2fs).
