# Level 9.3 — validação em hardware (TokyoPro)

**Data:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
**Logs:** `logs/level9.3-flash-20261211/`

## Escopo

| Autorizado | Feito |
|------------|-------|
| Flash só `recovery` | sim |
| Smoke | sim |
| VINTF/KM discovery | sim |
| Trustonic (auto + manual) | sim |
| HAL não destrutiva | tentativa (session TEE falhou) |
| RPMB RO | sim |
| FBE diagnóstico | sim |
| Rollback | **não necessário** |

---

## Pré-checks / flash

| Check | Resultado |
|-------|-----------|
| Serial / modelo | `EYDYTOAQAYLROBWO` / `TECTOY_5029Y` |
| unlocked | yes |
| LK fastboot (`is-userspace:no`) | OK |
| Hash L9.3 | **match** |
| 32 MiB | OK |
| Hash L9-prep rollback | **match** `5531b619…` |

```
Sending 'recovery' (32768 KB)  OKAY [  1.293s]
Writing 'recovery'             OKAY [  0.422s]
Finished. Total time: 1.719s
EXIT:0
```

---

## Smoke vs L9.2

| Item | L9.3 |
|------|------|
| Versão | `3.7.1_12-TokyoPro-level9.3-exp` |
| Level | `9.3-exp` |
| Touch `fts_ts` | OK |
| USB `mtp,adb` | OK |
| Brilho | 125 |
| Mapper dm | system/vendor/product/odm |
| Fstab L6 | OK |
| Regressão grave | **não** |

---

## Critério principal — descoberta Keymaster

### Evidência runtime (`recovery.log`)

```
I:Found separate manifest for 'android.hardware.keymaster': /vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml
I:Looking for 'android.hardware.keymaster' service in manifest
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
```

Prop: `[keymaster_ver]: [4.x]`  
**Sem** `TW_FORCE_KEYMASTER_VER` / prop estática forçada.

| Subcritério | Estado |
|-------------|--------|
| Leitura VINTF | **OK** (opendir → fragmento) |
| Versão 4.0 no XML | **OK** |
| `Get_Service_From_Manifest` | **OK** |
| `keymaster_ver` natural | **OK** (`4.x`) |
| Instância declarada | `@4.0::IKeymasterDevice/default` (VINTF) |
| Registro hwservicemanager / op. HAL | **não comprovado** (session TEE `res 4`) |

**Descoberta: cumprida. Utilização efetiva (op. HAL): não cumprida.**

---

## Trustonic

### Auto-start: **FALHA**

`ctl.start tokyopro_trustonic_start` → `Could not find 'tokyopro_trustonic_start'`.  
Serviço **não registado** no init.

**Causa raiz:** `init.recovery.mt6765.rc` no ramdisk tem **CRLF** (`\r\n`) nas linhas `import`:

```
import /init.recovery.trustonic.rc\r\n
```

Init tenta abrir path com `\r` → import falha → services do Trustonic nunca entram.  
O ficheiro `init.recovery.trustonic.rc` em si está LF-only e correto; o chmod/`t-base-tui` fix está no sítio certo mas **nunca é carregado**.

Correção na árvore (pós-teste, **sem** re-flash): `sed` removeu CR de `recovery/root/init.recovery.mt6765.rc` → aguarda Level 9.4.

### Manual (`sh tokyopro_trustonic_start.sh`): **OK** (idempotente)

| Serviço | Estado |
|---------|--------|
| allocator | OK |
| mcDriverDaemon | OK |
| tee / teeregistry | OK |
| keymaster@4.0.trustonic | OK (hwbinder aberto) |
| gatekeeper@1.0 | OK |

TA: banner `teeKeyMaster4` / API 4 → depois `open session res 4`.

---

## RPMB (RO)

`res 4` / `result(6)` persistente após daemon. Nodes presentes. Sem escrita.

## FBE

`fscrypt_initialize_systemwide_keys` **fail ×3** no boot (antes do stack Trustonic manual).  
`ro.crypto.state=encrypted`. Sem wipe/bypass.  
Primeira falha útil na cadeia decrypt: fscrypt com KM ainda não operacional no momento do boot (e session TEE falha mesmo após start manual).

---

## Recomendação Level 9.4

1. Rebuild com `init.recovery.mt6765.rc` **LF-only** (import Trustonic efetivo).  
2. Revalidar auto-start antes de `Process_Keymaster_Version` / fscrypt.  
3. RPMB open session — trilha separada.  
4. Só então reavaliar fscrypt.
