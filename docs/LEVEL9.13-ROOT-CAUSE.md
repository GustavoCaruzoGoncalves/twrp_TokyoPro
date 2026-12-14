# Level 9.13 — Root cause (L9.6 comparison / hypotheses)

## vs L9.6

| Pergunta | Resposta |
|----------|----------|
| 1. Bloqueio ready=0 por 18432 eliminado? | **Sim** — ready=1 com Store 4096 |
| 2. SFS4 reconhecido? | **Sim** — `diag_sfs4_magic` |
| 3. Bootstrap started? | **Sim** |
| 4. Did Trustonic advance beyond the gate? | **Sim** — chegou a Mounting/Format |
| 5. Secure World respondeu? | **Sim** (tee_log) |
| 6. TEE HALTED? | **Sim** (~60s) |
| 7. First point of divergence versus stock? | Mount SFS partition 1 **falha** → SWd declara **corrupted** → tenta **format** → falha (RO) → hang/HALTED |
| 8. Hypothesis L9.11/9.12? | * ==References====External links== ** Gate was artificial blockade; RO prevents Store update/format; SPS4 diag  |

## Causal chain (evidence L9.13)

1. Gate L9.12 permite bootstrap (novo).  
2. SWd tenta montar partition 1 (`Store_1.tf` via `--P1`).  
3. Mount falha → “Partition 1 is corrupted”.  
4. SWd tries **format** (written on host FS / safe state).
5. Format **falha** sob persist **RO**.  
6. MCP sessions fail (32/8); rpmb timesouts; **TEE HALTED**.

## Interpretation of “corrupted”

- ** Doesn't prove** that the 4096 B be random trash (magic SPS4 + stock KM4 OK on Android).
- **Prove** that SWd **in this recovery RO** does not mount the container and choose format path.
- Possible (non-exclusive) causes: RO prevents repair/write; mismatch `-r`/drivers; SPS state vs SWd expectation; RPMB.

## WHAT WAS NOT TRUSTONIC Success

Daemon running ≠ SWd ready ≠ KM ready. Props `tee.swd`/`km` corretamente **0**.
