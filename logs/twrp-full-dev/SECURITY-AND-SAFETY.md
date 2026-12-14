# SECURITY-AND-SAFETY — fase Full Dev

## Inviolable (without new authorisation)

| Alvo | Regra |
|---|---|
| Recovery stock final | Always restoreable; hash`b3d2457f... ` |
| 9.17.11 / 9.17.12 / 9.17.13 imgs | Unchangeable |
| Persist / Store_1.tf / RPMB | No Writing |
| NVRAM / NVDATA | No change |
| boot / vbmeta / LK / preloader | No change at this stage |
| Magisk / `tokyopro_tee_fix` | No change |
| Wipe / Format Date / FBE conversion | ** Forbidden** |
| Flash / fastboot experimental boot | ** Forbidden** until auth |

## Trustonic / PIN

- PIN lockscreen ≠ unlock FBE.  
- Do not “fix” FBE with HALs stub.
- `tee.swd=0` aceite.  
- Any operation that touches Store/RPMB requires dedicated auth (H1/H2 history).

## Crypto honesty

- Do not declare FBE PASS.
- Do not invent password UI without encrypted volume.
- Fix TWRP detection that marks encrypted/decrypted falsely (ilusory “safe” backup risk).

## Persist RO

Keep `fsflags=ro' in inspection builds until different policy authorized.

## Abortion criteria (future HW tests)

Same from 9.17.13: boot/GUI/touch/ADB failures, persist RW, divergent hash, USB without rollback → immediate stock.
