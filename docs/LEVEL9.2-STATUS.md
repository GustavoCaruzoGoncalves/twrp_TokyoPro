# TWRP Level 9.2 — status

**Date:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
**SHA-256:** `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
**Tamanho:** 32 MiB  
* ==References====External links==
**Flash:**Yes**(only `recovery`, serial `EYDYTOAQAYLROBWO`)
**Recovery on device:** Level 9.2-exp

Docs: `LEVEL9.2-VINTF-INTEGRATION.md`, `LEVEL9.2-KEYMASTER-DISCOVERY.md`, `LEVEL9.2-RPMB-DIAGNOSTIC.md`, `LEVEL9.2-HARDWARE-VALIDATION.md`  
Logs: `logs/level9.2-flash-20261211/`

## Objective

Corrigir **descoberta VINTF** do Keymaster 4.0 e ordem de start Trustonic, sem mascarar `keymaster_ver`.

## Flash result (summary)

| Etapa | Result |
|-------|-----------|
| Pre-checks | OK (serial, unlocked, LK fastboot, hashes, 32 MiB) |
| Flash recovery | OKAY / EXIT 0 |
| Smoke | OK (UI, fts_ts, ADB, mapper, fstab L6) |
| VINTF no ramdisk | OK (fragmento + manifest) |
| `keymaster_ver` runtime | **vazio** — bug `Exec_Cmd` newline → `Path_Exists` |
| Trustonic `on fs` | ♪ No, he went up alone ♪ |
| Trustonic manual (script) | processos OK; KM open session **res 4** |
| FBE | `fscrypt_initialize_systemwide_keys` fail ×3 |
| RPMB | `res 4` / `result(6)` (RO) |
| Rollback | not necessary |

## Success criteria

| Criteria | Estado |
|----------|--------|
| 1. VINTF reconhece KM 4.0 | Artefato/host **OK**; runtime TWRP **FALHA** |
| 2. Registered HIDL instance / op. | **FALHA** (`res 4`) |
| 3. Discovery without forced version | Prop empty; not forced — discovery** broken** |
| 4. Operation valid KM | **FALHA** |
| 5. fscrypt advances | **FALHA** |

**Main criteria (discovery + effective use KM 4.0): not fulfilled. **

## Bloqueios restantes → Level 9.3

1. Path trim returned by `find` in `Get Service From Manifest` (or fallback only `manifest.xml`)
2. Reliable start Trustonic before decrypt
3. RPMB open session (trilha separada, RO)  
4. Revalidate fscrypt after (1)+(2)

## Rollback (if needed)

```bash
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
```

## Maintained Levels

| Level | SHA-256 (prefixo) |
|-------|-------------------|
| 9-prep | `5531b619…d65f` |
| 9.1 | `18c21881…f17d` |
| 9.2 | `6975c5cf…76d1` |

L5–L8 artifacts and changelogs in ‘builds/experimental/’ intact (not overwritten in this flash).
