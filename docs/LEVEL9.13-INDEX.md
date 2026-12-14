# Level 9.13 — Index (hardware validation L9.12)

**Logs:** `logs/level9.13-hardware-validation/`  
* ==References====External links==

## Documentos

| Doc | Content |
|-----|----------|
| [FLASH-READBACK](LEVEL9.13-FLASH-READBACK.md) | Flash recovery-only |
| [HARDWARE-TEST](LEVEL9.13-HARDWARE-TEST.md) | Summary smoke |
| [PERSIST-GATE](LEVEL9.13-PERSIST-GATE.md) | Gate SFS4 em HW |
| [TRUSTONIC](LEVEL9.13-TRUSTONIC.md) | Bootstrap / HALTED |
| [ROOT-CAUSE](LEVEL9.13-ROOT-CAUSE.md) | vs L9.6 / hypotheses |
| [NEXT-STEPS](LEVEL9.13-NEXT-STEPS.md) | L9.14 proposta |

## Criteria §12

| Pergunta | Resposta |
|----------|----------|
| Flash recovery-only? | **Sim** |
| Readback MATCH? | **Sim** `a84c7306…7940` |
| L9.12 inicializou? | **Sim** `9.12-exp` |
| Persist physical RO? | **Sim** `mmcblk0p22` |
| SFS4 reconhecido? | **Sim** `diag_sfs4_magic` |
| Gate 18432 deixou de bloquear? | **Sim** ready=1 @ 4096 |
| Trustonic iniciou? | **Yes**(daemon/services) |
| Secure World respondeu? | **Sim** (mount/format logs) |
| Kinibi KM4 registado/usable? | Case yes; ** Non-operational** (`tee.km=0`) |
| TEE HALTED? | **Sim** (~60s) |
| Primeiro erro relevante? | `failed to mount partition 1` → corrupted → `failed to format` |
| Imagem final? | **L9.12** em recovery |

## Restrictions

| Item | Estado |
|------|--------|
| Other partitions | Recorded |
| Persist write | ** No** (RO; hash Store stable) |
| RPMB write | * Not caused by us * |
| userdata/metadata | intactos |
| Provisionamento | none |
| Source code | **not changed at this level |
