# FSTAB-ANALYSIS — 9.18.0

## Comparative fonts

| Source | userdata crypto flag |
|---|---|
| Vendor **LIVE** `/vendor/etc/fstab.mt6765` | `encryptable=footer` |
| Vendor **FOTA** (imagem stock) | `fileencryption=aes-256-xts` |
| TWRP ≤9.17.13 `recovery.fstab` | `fileencryption=aes-256-xts:aes-256-cts:v2` |
| TWRP **9.18.0** `recovery.fstab` | **`encryptable=footer`** (alinhado ao LIVE) |

## Origin of contradictory flags (pre-9.18)

1. Recovery inherited **FOTA**`fileencryption=...` → props `fbe.contents` / FBE appearance.
2. `/data` montava (volume **unencrypted**) → `Set_FBE_Status()` marcava `Is_Encrypted=1` **e** `Is_Decrypted=1`.  
3. `Set Crypto State()` forced `ro.crypto. state=encrypted`se unset.
4. Result in log 9.17.13: `Is Encrypted Is Decrypted' without password screen.

## Decision 9.18.0

- * * No** copy FOTA blindly.
- Recovery fstab userdata = **LIVE** (`encryptable=footer`).  
- FOTA `fileencryption` documented as future capacity (FBE reactivation requires auth + wipe).
- Runtime detection via state machine (FS/props evidence), not only fstab.

## Outras linhas (inalteradas)

metadata→md_udc, logical super, persist/tctpersist **RO**, MicroSD/OTG paths L6.
