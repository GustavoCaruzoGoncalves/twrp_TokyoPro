# FBE-ROOT-CAUSE-ANALYSIS — TokyoPro / Android 10 / v4FBP-0

** Scope:** investigation **HOST + non-destructive readings** (getprop/fstab).
**No** flash, wipe, FBE conversion or change of vendor.
** Evidence:** `evidence/`, `logs/baseline-freeze-20261214/android-stock/FBE-AUDIT.md`, live 2026-12-14 session.

---

## 1. Distinctions (required)

| Conceito | What's in this device? |
|---|---|
| PIN lockscreen | Credencial Gatekeeper + Synthetic Password no Android |
| Synthetic Password | Blob em `/data/system_de/…/spblob` + chaves Keystore |
| FDE | Criptografia de bloco (legado); fstab `encryptable=footer` **sem** crypto ativa |
| FBE | fscrypt per file (DE/CE); FOTA declares `fileencryption=aes-256-xts` |
| CE / DE | Keys per user / device; **absent** on baseline live |
| Keymaster / Gatekeeper | Trustonic HALs — funcionam no Android; PIN PASS |
| Trustonic TEE | Kinibi; `TEE HALTED=0` no baseline; `tee.swd=0` aceite |

**PIN Android PASS ≠ FBE ativo.**

---

## 2. Estado real do firmware live (2026-12-14)

| Item | Valor medido |
|---|---|
| `ro.crypto.state` | **`unencrypted`** |
| `ro.crypto.type` | * (empty — not 'file')* |
| Vendor fstab userdata | **`encryptable=footer`** |
| FOTA vendor fstab userdata | **`fileencryption=aes-256-xts`** |
| `/data` FS | f2fs montado rw |
| `/sys/fs/fscrypt` | **inexistente** (sem API sysfs tipicamente usada) |
| `user_keys` vold | non-operational as FBE |
| Keymaster / Gatekeeper / tee | **running** |
| PIN | funcional (lockscreen) |

Conclusion: the **userdata live is not under FBE**. The PHOTA **can** activate FBE, but the vendor **installed** has been changed to nofbe.

---

## 3. Why TWRP ** did not ask** password/PIN

Demonstrable causal chain:

1. * *Real filesystem:**unencrypted → any mount of `/data` in recovery reads files without unwrap CE.
2. ** TWRP's fstab** declares `fileencryption=aes-256-xts:aes-256-cts:v2` (FOTA/L6) inheritance, **not** fstab live.
3. In boot 9.17.13, the log shows:
   - `ro.crypto.state=encrypted` / `ro.crypto.type=file` (**props internas TWRP**, desalinhadas do Android live)
   - Flags `/data`: `Is_Encrypted` **e** `Is_Decrypted`
4. With `Is Decrypted`, the GUI flow **not** navigates to `decrypt` / `decrypt pin` (`NO DECRYPT PAGE SHOWN` in `recovery.log`).
5. Password pages ** exist** in the theme (`decrypt pin`, etc.) but ** are not invoked**.
6. `tokyopro fbe unlock. sh` is in mode **REFUSED** (RO-TEE) — there is no CE unlock even if asked.

Therefore: the absence of prompt **not** is “FBE running without password”; it is **unencrypted data** + **TWRP detection fooled by recovery fstab** + unlock stub off.

An artificial password screen should not be created.

---

## 4. Services and components (Android 10)

| Componente | Papel FBE | Estado TokyoPro |
|---|---|---|
| `vold` | metatata assembly + keys | running no OS; FBE paths inativos |
| `init` + first_stage_mount | metadata `md_udc` | presente |
| Keymaster 4.0 Trustonic | unwrap chaves | running OS |
| Gatekeeper Trustonic | verificar PIN | running OS |
| `gatekeeperd` | binder GK | running |
| fscrypt kernel | policies | userdata without policies Active FBE |
| TWRP `TW_INCLUDE_CRYPTO_FBE` | decrypt recovery | **ligado**, mas baseline unencrypted |
| `tokyopro_fbe_unlock.sh` | DE/EC post-boot recovery | **stub refuse** |

Owning libraries/HALs Trustonic**not** should be replaced by stubs that pretend to succeed.

---

## 5. FOTA vs Live Divergence (cause of FBE absence)

| Origem | Flag userdata |
|---|---|
| FOTA `5029Y-GB7TBRF2_4FBPTYP0` | `fileencryption=aes-256-xts` |
| Live `/vendor/etc/fstab.mt6765` | `encryptable=footer` |

Historical cause documented: vendor **nofbe** to avoid `enablefilecrypto failed` while TEE/Kinibi failed. Trustonic correction restored PIN ** without** restore FBE flag.

---

## 6. Answers to 8 mission questions

1. * *Why didn't TWRP ask for a pass? ** → unencrypted date + `Is Decrypted` + stub FBE off.
2. **Porque /data sem criptografia?** → **Sim** (`ro.crypto.state=unencrypted`, fstab footer).  
3. **FBE support in code without init?** →TWRP/`fileencryption` flags in fstab recovery exist; real unlock ** not initialized (stub).
4. **Fluxo CE?** → Ausente/recusado (`tokyopro_fbe_unlock` exit 1).  
5. **vold/KM/GK available? ** → No **Android** yes; in recovery the FBE path was not validated with real FBE.
6. **Trustonic na recovery?** →Partial/historical; unlock FBE deliberately refused on the RO line.
7. **TWRP correctly identify crypt? ** → ** Not reliably: fstab recovery 
8. **Limit A10 / v4FBP-0?** → Mainly **nofbe vendor** + need for wipe to reactivate FBE PHOTA; not just “bug TWRP”.

---

## 7. What to do

- Activate FBE on the device at this stage.
- Format Data / wipe without authorization.
- Restaurar vendor FOTA sem plano + backups.  
- Simulate password screen.
- Declarar FBE PASS.
