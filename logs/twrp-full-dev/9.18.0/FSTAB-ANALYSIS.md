# FSTAB-ANALYSIS — 9.18.0

## Fontes comparadas

| Fonte | userdata crypto flag |
|---|---|
| Vendor **LIVE** `/vendor/etc/fstab.mt6765` | `encryptable=footer` |
| Vendor **FOTA** (imagem stock) | `fileencryption=aes-256-xts` |
| TWRP ≤9.17.13 `recovery.fstab` | `fileencryption=aes-256-xts:aes-256-cts:v2` |
| TWRP **9.18.0** `recovery.fstab` | **`encryptable=footer`** (alinhado ao LIVE) |

## Origem das flags contraditórias (pré-9.18)

1. Recovery herdava **FOTA** `fileencryption=…` → props `fbe.contents` / aparência FBE.  
2. `/data` montava (volume **unencrypted**) → `Set_FBE_Status()` marcava `Is_Encrypted=1` **e** `Is_Decrypted=1`.  
3. `Set_Crypto_State()` forçava `ro.crypto.state=encrypted` se unset.  
4. Resultado no log 9.17.13: `Is_Encrypted Is_Decrypted` sem ecrã de senha.

## Decisão 9.18.0

- **Não** copiar FOTA cegamente.  
- Recovery fstab userdata = **LIVE** (`encryptable=footer`).  
- FOTA `fileencryption` documentado como capacidade futura (reativação FBE exige auth + wipe).  
- Detecção runtime via máquina de estados (evidência FS/props), não só fstab.

## Outras linhas (inalteradas)

metadata→md_udc, logical super, persist/tctpersist **RO**, MicroSD/OTG paths L6.
