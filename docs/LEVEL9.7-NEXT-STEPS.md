# Level 9.7 — Hypothesis and next steps

## Ordered hypotheses

| # | Hypothesis | Favourable | Contrary | Trust |
|---|----------|-----------|-----------|-----------|
| 1 | Falha mount armazenamento seguro SWd | msg SWd; default after mount; Store 1 | — | **alta** |
| 3 | Need for writing persist | stock RW; `mcRegistry store`/fwrite; RO L9.6 | sem strace O_RDWR no evento | **alta** |
| 7 | SIGALRM by blocked operation | alarm+select; signal 14 after 50s hung | — | **alta** (sintoma) |
| 6 | Timeout userspace/kernel | MCP 10×5; alarm daemon | — | **alta** (mecanismo) |
| 5 | Comms driver/SWd | MCP Silence | admin_open OK; ABI MATCH | average (effect) |
| 8 | Corrida init 1s | tee/KM ausentes; bootstrapped vazio | does not cause HALTED alone | ** High** (secondary) |
| 2 | Persist incompleta | — | Store/auth tamanhos/hash OK | baixa |
| 4 | Auth/integridade | L9.5 res 32 com tmpfs | L9.6 sem res 32; HALT no mount | medium-low |
| 10 | RPMB causa raiz | timeouts | depois do HALT; result 15 = daemon | baixa |
| 9 | Protocol 410 incompatible | — | blobs MATCH stock | baixa |

## Next technical milestone (L9.8 — only with authorisation)

1. ** Fix bootstrap readinss** (without blind sleep; do not install early KM).
2. **Document of product decision** on persist:
   - keep RO 
   - authorisation **explicit** for mounting RW **minimum** only of `persist` (yet without wipe/RPMB write), auditing which files the daemon changes.
3. Do not manufacture Store/authtok; do not bypass downgrade.
4. Runtime: confirm that with RW SWd passes 'Mounting Partition 1' without HALT.
5. Only then KM/HIDL/FBE.

## Instrumentation limit

- SWd message without NWd symbols.
- Sem strace no instante do open (coleta futura opcional, ainda RO-first).  
- Fault UUID 0705: association by prefix, does not prove bug in `.drbin' itself.
