# Level 9.3 — Keymaster Discovery Correction

**Branch:** `level9.3-keymaster-discovery` (device tree + `bootable/recovery`)  
**Base:** Level 9.2 (VINTF intacto)  
== sync, corrected by elderman ==

## Diagnosis (L9.2, confirmed)

| Evidence | Valor |
|-----------|--------|
| Fragmento VINTF no ramdisk | `android.hardware.keymaster@4.0.xml` presente |
| Parse host do XML | version **4.0** |
| `recovery.log` | `Using keymaster version ''` |
| Logs ausentes | `Looking for…` / `Found version…` |
| Causa | `Exec_Cmd`/`fgets` deixa `\n` no path → `stat(path+"\n")` falha |

Prova host: `Path_Exists("/…/keymaster@4.0.xml")` True; com `"\n"` → False.

* The manifesto is not the problem. VINTF was not changed to “pass” the test.

## Onde o newline entra / onde se remove

```
find … -name '*android.hardware.keymaster*'
        │
        ▼
Exec_Cmd → __popen → fgets()  →  result += buffer   // inclui '\n'
        │
        ▼
filename = result // L9.2: DO NOT sanitize
        │
        ▼
Path_Exists(filename) → stat()    // FALHA com '\n'
```

Correction L9.3:

1. **First:** `Find Vintf Fragment Dir()` via `opener`/`readdir` — **without** shell stdout.
2. **Fallback `find`:**`Sanitize Cmd Path()` — first line, trim CR/LF/spaces; requires `Is Regular File`; respect command RC.
3. Null-check em `<name>` do XML.

Diff: `patches/level9.3/twrp-functions-Get_Service_From_Manifest.diff`

## What we don't do

- `TW_FORCE_KEYMASTER_VER` / `keymaster_ver=4.0` em props  
- Remove Validations
- Change fragments VINTF only to mask the bug

## Testes host

`tests/level9.3/run all.sh` — path+LF/CRLF, empty, non-existent, dir, find RC

## Post-flash (2026-12-11) — **confirmed**

```
I:Found separate manifest for 'android.hardware.keymaster': …/android.hardware.keymaster@4.0.xml
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
[keymaster_ver]: [4.x]
```

No forced version. See ‘LEVEL9.3-HARDWARE-VALIDATION.md’.
Op. HAL / fscrypt ainda bloqueados por Trustonic auto (CRLF import) + RPMB `res 4`.
