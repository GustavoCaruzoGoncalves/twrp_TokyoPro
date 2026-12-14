# Level 9.2 — VINTF integration (Keymaster)

**Firmware:** stock v4FBP-0 · **Artefato:** `LEVEL9.2-exp.img`  
* * Rule:** minimum declaration in recovery; ** Full dump of 'manifest.xml' stock.
**Post-flash:**see `LEVEL9.2-HARDWARE-VALIDATION.md`.

## Stock (`/vendor/etc/vintf/`)

| Item | Valor |
|------|-------|
| Device manifest | `/vendor/etc/vintf/manifest.xml` (~20 KiB, muitos HALs) |
| Fragmentos em `manifest/` | only `cas@1.1`, `gpu@1.0` — **Keymaster is in the aggregate manifesto** |
| Keymaster | `android.hardware.keymaster` · HIDL · **4.0** · `IKeymasterDevice/default` · hwbinder |
| Gatekeeper | `1.0` · `IGatekeeper/default` |
| Trustonic | `vendor.trustonic.tee` / `teeregistry` · default |

## TWRP L9.2 (minimum no ramdisk)

1. `vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml`  
2. `…/android.hardware.gatekeeper@1.0.xml`  
3. `…/vendor.trustonic.tee@1.0.xml`  
4. `…/vendor.trustonic.teeregistry@1.0.xml`  
5. `vendor/etc/vintf/manifest.xml` — fallback KM/GK/TEE  

Campos: blocos `<hal>` literais do stock. **Sem** `keymaster_ver` em props.

## Validation device (2026-12-11)

| Teste | Result |
|-------|-----------|
| Arquivos presentes no recovery | **OK** |
| `find *android.hardware.keymaster*` | path do fragmento |
| Parse host do XML do device | **version 4.0** |
| `Get Service From Manifest' on boot | **falha** → `keymaster_ver=''` |
| Compatible with stock declaration (fields) | ** (name/version/instance) |

### Bug runtime

‘Exec Cmd’ concatena `fgets’ With '\n'**. `Path Exists(filename)` fails → does not enter parse → does not use fallback `manifest.xml`.

Evidence: log without `Looking for` / `Found version`; empty prop; proof `exists(path+\n)===False`.

## Implication

VINTF on the artifact is correct. The discovery ** effective** by TWRP binary in this hardware ** did not occur. Correction → Level 9.3 (trim or remove loose fragment to force clean fallback).
