# Level 9.13 — Índice (hardware validation L9.12)

**Logs:** `logs/level9.13-hardware-validation/`  
**Imagem no device:** L9.12-exp (sem rollback)

## Documentos

| Doc | Conteúdo |
|-----|----------|
| [FLASH-READBACK](LEVEL9.13-FLASH-READBACK.md) | Flash recovery-only |
| [HARDWARE-TEST](LEVEL9.13-HARDWARE-TEST.md) | Resumo smoke |
| [PERSIST-GATE](LEVEL9.13-PERSIST-GATE.md) | Gate SFS4 em HW |
| [TRUSTONIC](LEVEL9.13-TRUSTONIC.md) | Bootstrap / HALTED |
| [ROOT-CAUSE](LEVEL9.13-ROOT-CAUSE.md) | vs L9.6 / hipóteses |
| [NEXT-STEPS](LEVEL9.13-NEXT-STEPS.md) | L9.14 proposta |

## Critérios §12

| Pergunta | Resposta |
|----------|----------|
| Flash recovery-only? | **Sim** |
| Readback MATCH? | **Sim** `a84c7306…7940` |
| L9.12 inicializou? | **Sim** `9.12-exp` |
| Persist RO física? | **Sim** `mmcblk0p22` |
| SFS4 reconhecido? | **Sim** `diag_sfs4_magic` |
| Gate 18432 deixou de bloquear? | **Sim** ready=1 @ 4096 |
| Trustonic iniciou? | **Sim** (daemon/serviços) |
| Secure World respondeu? | **Sim** (mount/format logs) |
| Kinibi KM4 registado/usable? | Processo sim; **operacional não** (`tee.km=0`) |
| TEE HALTED? | **Sim** (~60s) |
| Primeiro erro relevante? | `failed to mount partition 1` → corrupted → `failed to format` |
| Imagem final? | **L9.12** em recovery |

## Restrições

| Item | Estado |
|------|--------|
| Outras partições | **não** gravadas |
| Persist write | **não** (RO; hash Store estável) |
| RPMB write | **não** provocada por nós |
| userdata/metadata | intactos |
| Provisionamento | nenhum |
| Código-fonte | **não** alterado neste nível |
