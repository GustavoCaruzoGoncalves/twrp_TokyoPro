# Level 9.3 — correção da descoberta Keymaster

**Branch:** `level9.3-keymaster-discovery` (device tree + `bootable/recovery`)  
**Base:** Level 9.2 (VINTF intacto)  
**Flash:** **não** nesta etapa

## Diagnóstico (L9.2, confirmado)

| Evidência | Valor |
|-----------|--------|
| Fragmento VINTF no ramdisk | `android.hardware.keymaster@4.0.xml` presente |
| Parse host do XML | version **4.0** |
| `recovery.log` | `Using keymaster version ''` |
| Logs ausentes | `Looking for…` / `Found version…` |
| Causa | `Exec_Cmd`/`fgets` deixa `\n` no path → `stat(path+"\n")` falha |

Prova host: `Path_Exists("/…/keymaster@4.0.xml")` True; com `"\n"` → False.

**O manifesto não é o problema.** Não se alterou VINTF para “passar” no teste.

## Onde o newline entra / onde se remove

```
find … -name '*android.hardware.keymaster*'
        │
        ▼
Exec_Cmd → __popen → fgets()  →  result += buffer   // inclui '\n'
        │
        ▼
filename = result                 // L9.2: NÃO sanitizava
        │
        ▼
Path_Exists(filename) → stat()    // FALHA com '\n'
```

Correção L9.3:

1. **Primário:** `Find_Vintf_Fragment_Dir()` via `opendir`/`readdir` — **sem** stdout de shell.  
2. **Fallback `find`:** `Sanitize_Cmd_Path()` — primeira linha, trim CR/LF/espaços; exige `Is_Regular_File`; respeita RC do comando.  
3. Null-check em `<name>` do XML.

Diff: `patches/level9.3/twrp-functions-Get_Service_From_Manifest.diff`

## O que **não** fazemos

- `TW_FORCE_KEYMASTER_VER` / `keymaster_ver=4.0` em props  
- Remover validações  
- Alterar fragmentos VINTF só para mascarar o bug  

## Testes host

`tests/level9.3/run_all.sh` — path+LF/CRLF, vazio, inexistente, dir, find RC≠0, KM 4.0, sem KM, multi-HAL, gatekeeper/tee sem regressão.

## Pós-flash (2026-12-11) — **confirmado**

```
I:Found separate manifest for 'android.hardware.keymaster': …/android.hardware.keymaster@4.0.xml
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
[keymaster_ver]: [4.x]
```

Sem forçar versão. Ver `LEVEL9.3-HARDWARE-VALIDATION.md`.  
Op. HAL / fscrypt ainda bloqueados por Trustonic auto (CRLF import) + RPMB `res 4`.
