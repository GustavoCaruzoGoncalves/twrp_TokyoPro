# Level 9.2 — integração VINTF (Keymaster)

**Firmware:** stock v4FBP-0 · **Artefato:** `LEVEL9.2-exp.img`  
**Regra:** declaração mínima no recovery; **não** dump completo do `manifest.xml` stock.  
**Pós-flash:** ver `LEVEL9.2-HARDWARE-VALIDATION.md`.

## Stock (`/vendor/etc/vintf/`)

| Item | Valor |
|------|-------|
| Device manifest | `/vendor/etc/vintf/manifest.xml` (~20 KiB, muitos HALs) |
| Fragmentos em `manifest/` | só `cas@1.1`, `gpu@1.0` — **Keymaster está no manifesto agregado** |
| Keymaster | `android.hardware.keymaster` · HIDL · **4.0** · `IKeymasterDevice/default` · hwbinder |
| Gatekeeper | `1.0` · `IGatekeeper/default` |
| Trustonic | `vendor.trustonic.tee` / `teeregistry` · default |

## TWRP L9.2 (mínimo no ramdisk)

1. `vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml`  
2. `…/android.hardware.gatekeeper@1.0.xml`  
3. `…/vendor.trustonic.tee@1.0.xml`  
4. `…/vendor.trustonic.teeregistry@1.0.xml`  
5. `vendor/etc/vintf/manifest.xml` — fallback KM/GK/TEE  

Campos: blocos `<hal>` literais do stock. **Sem** `keymaster_ver` em props.

## Validação device (2026-12-11)

| Teste | Resultado |
|-------|-----------|
| Arquivos presentes no recovery | **OK** |
| `find *android.hardware.keymaster*` | path do fragmento |
| Parse host do XML do device | **version 4.0** |
| `Get_Service_From_Manifest` no boot | **falha** → `keymaster_ver=''` |
| Compatível com declaração stock (campos) | **sim** (nome/versão/instância) |

### Bug runtime

`Exec_Cmd` concatena `fgets` **com `\n`**. `Path_Exists(filename)` falha → não entra no parse → não usa fallback `manifest.xml`.

Evidência: log sem `Looking for` / `Found version`; prop vazia; prova `exists(path+\n)==False`.

## Implicação

VINTF no artefato está correto. A descoberta **efetiva** pelo binário TWRP neste hardware **não** ocorreu. Correção → Level 9.3 (trim ou remover fragmento solto para forçar fallback limpo).
