# Level 9.11 — Root cause da divergência + impacto TWRP

## Divergência Store (18432 → 4096)

### Hipóteses

| # | Hipótese | A favor | Contra | Confiança | Dado em falta |
|---|----------|---------|--------|-----------|---------------|
| 1 | Atualização legítima SFS no stock | Stock Trustonic+KM4 OK; magic `SFS4`; page-aligned; daemon `store`/`ftruncate` | Sem captura do write | **média-alta** | strace/audit stock (root) |
| 2 | Registry recriado no boot stock | Tamanho “limpo” 4096; header coerente | Auth mtime estável (recriação parcial?) | **média** | diff estrutural vs 18432 |
| 3 | Update incremental interno | Strings So.* store | Mudança de tamanho grande | **média-baixa** | binário antigo |
| 4 | Estado antigo substituído | SHA/tamanho mudaram; mtime Store mudou (19:04→19:49 no relógio do device) | — | **alta** (substituição de conteúdo) | quem escreveu |
| 5 | Arquivo incompleto | Esparsidade | Stock FBE/KM4 funcionou → host Store **suficiente** para stock | **baixa** | prova SWd |
| 6 | Truncamento acidental | Tamanho caiu | Magic + alinhamento + stock OK | **baixa-média** | primeiros 4K do antigo |
| 7 | Diff versão/config Trustonic | SFS4 version fields | Daemon NWd idêntico stock/TWRP | **baixa** | versão SWd |
| 8 | Recuperação natural Trustonic | `cleanupSP`/`cleanupTrustlet` strings; failure_records presente | Sem log do evento | **baixa-média** | logcat stock do momento |

**Escolha única:** **não**. A melhor leitura agregada: **substituição/atualização natural sob stock RW (hipóteses 1+4)**, com validade **para o stock** suportada pelo KM4 operacional; validade do mesmo ficheiro para **mount SWd sob TWRP RO** permanece **não comprovada**.

## Impacto na falha TWRP (TEE HALTED)

| Sintoma | Ligação ao Store 4096 | Ligação a RO | Ligação a `-r`/bootstrap |
|---------|----------------------|--------------|--------------------------|
| Gate L9.6 `ready=0` | **Direta** (expect 18432) | — | bootstrap aborta |
| `Mounting partition 1` hang (L9.6 histórico) | possível (conteúdo SFS) | **forte** (RO bloqueia update host) | secundária |
| MCP 50s / TEE HALTED | via mount SWd | via RO | drivers em falta |
| KM4 down | consequência do TEE | — | ordem start |
| RPMB timeout | separado / paralelo | — | — |

### Separação causal

1. **Persist/host SFS** — conteúdo Store + RO vs RW  
2. **Bootstrap NWd** — gate tamanho; script vs init; auth path  
3. **Daemon lifecycle** — já mitigado em L9.6 (não-oneshot)  
4. **Secure World** — mount partition 1  
5. **RPMB** — evidência independente incompleta  

Para **comprovar** Store 4096 ↔ HALTED: bootstrap com gate atualizado + persist **ainda RO** + capturar se `Mounting partition 1` persiste.  
Para **comprovar** RO ↔ HALTED: exigiria teste RW (**fora** de L9.11).

## Primeiro ponto de divergência (operacional)

Historicamente (L9.8): após `admin_open`, mount SWd com host RO.  
**Agora adicional:** antes disso, o **gate L9.6** pode impedir o start do Trustonic por causa do tamanho 4096.
