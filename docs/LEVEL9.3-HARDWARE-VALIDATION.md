# Level 9.3 — hardware validation (TokyoPro)

**Date:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
**Logs:** `logs/level9.3-flash-20261211/`

## Scope

| Authorized | Feito |
|------------|-------|
| Flash only `recovery' | sim |
| Smoke | sim |
| VINTF/KM discovery | sim |
| Trustonic (auto + manual) | sim |
| Non-destructive HAL | attempt (session TEE failed) |
| RPMB RO | sim |
| Diagnostic FBE | sim |
| Rollback | **not necessary** |

---

## Pre-checks / flash

| Check | Result |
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
| Version | `3.7.1_12-TokyoPro-level9.3-exp` |
| Level | `9.3-exp` |
| Touch `fts_ts` | OK |
| USB `mtp,adb` | OK |
| Brilho | 125 |
| Mapper dm | system/vendor/product/odm |
| Fstab L6 | OK |
| Severe regression | ** No |

---

## Main criterion — Keymaster discovery

### Evidence runtime (`recovery.log`)

```
I:Found separate manifest for 'android.hardware.keymaster': /vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml
I:Looking for 'android.hardware.keymaster' service in manifest
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
```

Prop: `[keymaster_ver]: [4.x]`  
** No** `TW FORCE KEYMASTER VER` / forced static prop.

| Sub-criteria | Estado |
|-------------|--------|
| Leitura VINTF | **OK** (opendir → fragmento) |
| Version 4.0 in XML | **OK** |
| `Get_Service_From_Manifest` | **OK** |
| `keymaster_ver` natural | **OK** (`4.x`) |
| Reported body | `@4.0::IKeymasterDevice/default` (VINTF) |
| Registro hwservicemanager / op. HAL | ** Unproven** (session TEE `res 4`) |

* *Discovery: accomplished. Effective use (op. HAL): not fulfilled. **

---

## Trustonic

### Auto-start: **FALHA**

`ctl.start tokyopro_trustonic_start` → `Could not find 'tokyopro_trustonic_start'`.  
Service **not registered** in init.

**Causa raiz:** `init.recovery.mt6765.rc` no ramdisk tem **CRLF** (`\r\n`) nas linhas `import`:

```
import /init.recovery.trustonic.rc\r\n
```

Init tenta abrir path com `\r` → import falha → services do Trustonic nunca entram.  
The `init.recovery file. trustonic.rc` itself is LF-only and correct; the chmod/`t-base-tui` fix is in the right place but ** is never loaded**.

Tree correction (post-test, ** without** re-flash): `sed` removed CR from `recovery/root/init.recovery. mt6765.rc` → awaits Level 9.4.

### Manual (`sh tokyopro_trustonic_start.sh`): **OK** (idempotente)

| Service | Estado |
|---------|--------|
| allocator | OK |
| mcDriverDaemon | OK |
| tee / teeregistry | OK |
| keymaster@4.0.trustonic | OK (hwbinder aberto) |
| gatekeeper@1.0 | OK |

TA: banner `teeKeyMaster4` / API 4 → depois `open session res 4`.

---

## RPMB (RO)

'res 4` / 'result(6)' persistent after daemon. Nodes present. No writing.

## FBE

`fscrypt initialize systemwide keys` **fail ×3** on boot (before manual Trustonic stack).
`ro.crypto.state=encrypted`. Sem wipe/bypass.  
First useful failure in the decrypt chain: fscrypt with KM not yet operational at boot time (and session TEE fails even after manual start).

---

## Recommendation Level 9.4

1. Rebuild com `init.recovery.mt6765.rc` **LF-only** (import Trustonic efetivo).  
2. Revalidar auto-start antes de `Process_Keymaster_Version` / fscrypt.  
3. RPMB open session — trilha separada.  
4. Only then reevaluate fscrypt.
