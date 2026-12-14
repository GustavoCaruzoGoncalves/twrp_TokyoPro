# TWRP Level 9.2 — status

**Data:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
**SHA-256:** `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
**Tamanho:** 32 MiB  
**Versão:** `3.7.1_12-TokyoPro-level9.2-exp`  
**Flash:** **sim** (somente `recovery`, serial `EYDYTOAQAYLROBWO`)  
**Recovery no aparelho:** Level 9.2-exp  

Docs: `LEVEL9.2-VINTF-INTEGRATION.md`, `LEVEL9.2-KEYMASTER-DISCOVERY.md`, `LEVEL9.2-RPMB-DIAGNOSTIC.md`, `LEVEL9.2-HARDWARE-VALIDATION.md`  
Logs: `logs/level9.2-flash-20261211/`

## Objetivo

Corrigir **descoberta VINTF** do Keymaster 4.0 e ordem de start Trustonic, sem mascarar `keymaster_ver`.

## Resultado do flash (resumo)

| Etapa | Resultado |
|-------|-----------|
| Pré-checks | OK (serial, unlocked, LK fastboot, hashes, 32 MiB) |
| Flash recovery | OKAY / EXIT 0 |
| Smoke | OK (UI, fts_ts, ADB, mapper, fstab L6) |
| VINTF no ramdisk | OK (fragmento + manifest) |
| `keymaster_ver` runtime | **vazio** — bug `Exec_Cmd` newline → `Path_Exists` |
| Trustonic `on fs` | **não** subiu sozinho |
| Trustonic manual (script) | processos OK; KM open session **res 4** |
| FBE | `fscrypt_initialize_systemwide_keys` fail ×3 |
| RPMB | `res 4` / `result(6)` (RO) |
| Rollback | não necessário |

## Critérios de sucesso

| Critério | Estado |
|----------|--------|
| 1. VINTF reconhece KM 4.0 | Artefato/host **OK**; runtime TWRP **FALHA** |
| 2. Instância HIDL registrada / op. | **FALHA** (`res 4`) |
| 3. Descoberta sem versão forçada | Prop vazia; não forçado — discovery **quebrada** |
| 4. Operação KM válida | **FALHA** |
| 5. fscrypt avança | **FALHA** |

**Critério principal (descoberta+uso efetivo KM 4.0): não cumprido.**

## Bloqueios restantes → Level 9.3

1. Trim do path retornado por `find` em `Get_Service_From_Manifest` (ou fallback só `manifest.xml`)  
2. Start Trustonic confiável antes do decrypt  
3. RPMB open session (trilha separada, RO)  
4. Revalidar fscrypt após (1)+(2)

## Rollback (se precisar)

```bash
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
```

## Levels preservados

| Nível | SHA-256 (prefixo) |
|-------|-------------------|
| 9-prep | `5531b619…d65f` |
| 9.1 | `18c21881…f17d` |
| 9.2 | `6975c5cf…76d1` |

Artefatos L5–L8 e changelogs em `builds/experimental/` intactos (não sobrescritos neste flash).
