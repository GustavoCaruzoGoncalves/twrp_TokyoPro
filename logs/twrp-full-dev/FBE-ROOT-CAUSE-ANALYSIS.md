# FBE-ROOT-CAUSE-ANALYSIS — TokyoPro / Android 10 / v4FBP-0

**Escopo:** investigação **HOST + leituras não destrutivas** (getprop/fstab).  
**Sem** flash, wipe, conversão FBE ou alteração de vendor.  
**Evidências:** `evidence/`, `logs/baseline-freeze-20261214/android-stock/FBE-AUDIT.md`, sessão live 2026-12-14.

---

## 1. Distinções (obrigatórias)

| Conceito | O que é neste aparelho |
|---|---|
| PIN lockscreen | Credencial Gatekeeper + Synthetic Password no Android |
| Synthetic Password | Blob em `/data/system_de/…/spblob` + chaves Keystore |
| FDE | Criptografia de bloco (legado); fstab `encryptable=footer` **sem** crypto ativa |
| FBE | fscrypt por ficheiro (DE/CE); FOTA declara `fileencryption=aes-256-xts` |
| CE / DE | Chaves por utilizador / device; **ausentes** no baseline live |
| Keymaster / Gatekeeper | Trustonic HALs — funcionam no Android; PIN PASS |
| Trustonic TEE | Kinibi; `TEE HALTED=0` no baseline; `tee.swd=0` aceite |

**PIN Android PASS ≠ FBE ativo.**

---

## 2. Estado real do firmware live (2026-12-14)

| Item | Valor medido |
|---|---|
| `ro.crypto.state` | **`unencrypted`** |
| `ro.crypto.type` | *(vazio — não `file`)* |
| Vendor fstab userdata | **`encryptable=footer`** |
| FOTA vendor fstab userdata | **`fileencryption=aes-256-xts`** |
| `/data` FS | f2fs montado rw |
| `/sys/fs/fscrypt` | **inexistente** (sem API sysfs tipicamente usada) |
| `user_keys` vold | não operacional como FBE |
| Keymaster / Gatekeeper / tee | **running** |
| PIN | funcional (lockscreen) |

Conclusão: o **userdata live não está sob FBE**. O FOTA **pode** ativar FBE, mas o vendor **instalado** foi alterado para nofbe.

---

## 3. Por que a TWRP **não pediu** senha/PIN

Cadeia causal demonstrável:

1. **Filesystem real:** unencrypted → qualquer mount de `/data` em recovery lê ficheiros sem unwrap CE.
2. **fstab da TWRP** declara `fileencryption=aes-256-xts:aes-256-cts:v2` (herança FOTA/L6), **não** o fstab live.
3. No boot 9.17.13, o log mostra:
   - `ro.crypto.state=encrypted` / `ro.crypto.type=file` (**props internas TWRP**, desalinhadas do Android live)
   - Flags `/data`: `Is_Encrypted` **e** `Is_Decrypted`
4. Com `Is_Decrypted`, o fluxo GUI **não** navega para `decrypt` / `decrypt_pin` (`NO_DECRYPT_PAGE_SHOWN` no `recovery.log`).
5. Páginas de senha **existem** no tema (`decrypt_pin`, etc.) mas **não são invocadas**.
6. `tokyopro_fbe_unlock.sh` está em modo **REFUSED** (RO-TEE) — não há unlock CE mesmo que se pedisse.

Portanto: a ausência de prompt **não** é “FBE a funcionar sem senha”; é **dados não criptografados** + **detecção TWRP enganada pelo fstab da recovery** + stub de unlock desligado.

Não se deve criar um ecrã de senha artificial.

---

## 4. Serviços e componentes (Android 10)

| Componente | Papel FBE | Estado TokyoPro |
|---|---|---|
| `vold` | montagem metadata + keys | running no OS; FBE paths inativos |
| `init` + first_stage_mount | metadata `md_udc` | presente |
| Keymaster 4.0 Trustonic | unwrap chaves | running OS |
| Gatekeeper Trustonic | verificar PIN | running OS |
| `gatekeeperd` | binder GK | running |
| fscrypt kernel | políticas | userdata sem políticas FBE ativas |
| TWRP `TW_INCLUDE_CRYPTO_FBE` | decrypt recovery | **ligado**, mas baseline unencrypted |
| `tokyopro_fbe_unlock.sh` | DE/CE pós-boot recovery | **stub refuse** |

Bibliotecas/HALs proprietárias Trustonic **não** devem ser substituídas por stubs que finjam sucesso.

---

## 5. Divergência FOTA vs live (causa raiz da ausência de FBE)

| Origem | Flag userdata |
|---|---|
| FOTA `5029Y-GB7TBRF2_4FBPTYP0` | `fileencryption=aes-256-xts` |
| Live `/vendor/etc/fstab.mt6765` | `encryptable=footer` |

Causa histórica documentada: vendor **nofbe** para evitar `enablefilecrypto_failed` enquanto TEE/Kinibi falhava. A correção Trustonic restabeleceu PIN **sem** repor a flag FBE.

---

## 6. Respostas às 8 perguntas da missão

1. **Por que TWRP não pediu credencial?** → data unencrypted + `Is_Decrypted` + stub FBE off.  
2. **Porque /data sem criptografia?** → **Sim** (`ro.crypto.state=unencrypted`, fstab footer).  
3. **Suporte FBE no código sem init?** → Flags TWRP/`fileencryption` no fstab recovery existem; unlock real **não** inicializado (stub).  
4. **Fluxo CE?** → Ausente/recusado (`tokyopro_fbe_unlock` exit 1).  
5. **vold/KM/GK disponíveis?** → No **Android** sim; em recovery o caminho FBE não foi validado com FBE real.  
6. **Trustonic na recovery?** → Parcial/histórico; unlock FBE deliberadamente recusado na linha RO.  
7. **TWRP identifica crypto corretamente?** → **Não** de forma fiável: fstab recovery ≠ vendor live.  
8. **Limitação A10 / v4FBP-0?** → Principalmente **nofbe vendor** + necessidade de wipe para reativar FBE FOTA; não é só “bug TWRP”.

---

## 7. O que **não** fazer

- Ativar FBE no aparelho nesta fase.  
- Format Data / wipe sem autorização.  
- Restaurar vendor FOTA sem plano + backups.  
- Simular ecrã de senha.  
- Declarar FBE PASS.
