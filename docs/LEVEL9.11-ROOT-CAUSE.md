# Level 9.11 — Root cause of divergence + TWRP impact

## Divergency Store (18432 → 4096)

### Hypothesis

| # | Hypothesis | A favor | Contra | Trust | Dado em falta |
|---|----------|---------|--------|-----------|---------------|
| 1 | Legitimate SPS update in stock | Stock Trustonic+KM4 OK; magic `SFS4`; page-aligned; daemon `store`/`ftruncate` | Sem captura do write | ** High-average** | strace/audit stock (root) |
| 2 | Registry Recreated in Stock Boot | Tamanho “limpo” 4096; header coerente | Auth mtime stable (partial recreation?) | ** Average** | diff estrutural vs 18432 |
| 3 | Update incremental interno | Strings So.* store | Big size change | ==References== | old binary |
| 4 | Former replaced state | SHA/size changed; mtime Store changed (19:04→19:49 on device clock) | — | ** High** (substitution of content) | quem escreveu |
| 5 | File incomplete | Esparsidade | Stock FBE/KM4 funcionou → host Store **suficiente** para stock | **baixa** | prova SWd |
| 6 | Truncamento acidental | Tamanho caiu | Magic + alinhamento + stock OK | ==References== | primeiros 4K do antigo |
| 7 | Diff version/config Trustonic | SFS4 version fields | Daemon NWd identical stock/TWRP | **baixa** | SWd version |
| 8 | Natural Recovery Trustonic | `cleanupSP`/`cleanupTrustlet` strings; failure_records presente | Sem log do evento | ==References== | logcat stock do momento |

**Single choice:** **No**. The best aggregate reading: **Natural replacement/update under stock RW (hypotheses 1+4)**, valid **for stock**supported by KM4 operating; validity of the same file for **SWd mount under TWRP RO** remains unproven**.

## Impacto na falha TWRP (TEE HALTED)

| Sintoma | Store connection 4096 | RO Connection | Connection to `-r`/bootstrap |
|---------|----------------------|--------------|--------------------------|
| Gate L9.6 `ready=0` | **Direta** (expect 18432) | — | bootstrap aborta |
| `Mounting partition 1` hang (L9.6 historical) | possible (FSS content) | **forte** (RO bloqueia update host) | secondary |
| MCP 50s / TEE HALTED | via mount SWd | via RO | drivers em falta |
| KM4 down | consequence of TEE | — | ordem start |
| RPMB timeout | separado / paralelo | — | — |

### Causal separation

1. **Persist/host SPS** — Store content + RO vs RW
2. **Bootstrap NWd** — gate tamanho; script vs init; auth path  
3. **Daemon lifecycle** — already mitigated in L9.6 (non-oneshot)
4. **Secure World** — mount partition 1  
5. **RPMB** — incomplete independent evidence

Para **comprovar** Store 4096 ↔ HALTED: bootstrap com gate atualizado + persist **ainda RO** + capturar se `Mounting partition 1` persiste.  
Para **comprovar** RO ↔ HALTED: exigiria teste RW (**fora** de L9.11).

## First point of divergence (operational)

Historically (L9.8): after `admin open`, SWd mount with RO host.
**Agora adicional:** antes disso, o **gate L9.6** pode impedir o start do Trustonic por causa do tamanho 4096.
