# Level 9.7 — Hipóteses e próximos passos

## Hipóteses ordenadas

| # | Hipótese | Favorável | Contrária | Confiança |
|---|----------|-----------|-----------|-----------|
| 1 | Falha mount armazenamento seguro SWd | msg SWd; fault após mount; Store_1 | — | **alta** |
| 3 | Necessidade de escrita em persist | stock RW; `mcRegistry store`/fwrite; RO L9.6 | sem strace O_RDWR no evento | **alta** |
| 7 | SIGALRM por operação bloqueada | alarm+select; signal 14 após 50s hung | — | **alta** (sintoma) |
| 6 | Timeout userspace/kernel | MCP 10×5; alarm daemon | — | **alta** (mecanismo) |
| 5 | Comms driver/SWd | MCP silêncio | admin_open OK; ABI MATCH | média (efeito) |
| 8 | Corrida init 1s | tee/KM ausentes; bootstrapped vazio | não causa HALTED sozinho | **alta** (secundária) |
| 2 | Persist incompleta | — | Store/auth tamanhos/hash OK | baixa |
| 4 | Auth/integridade | L9.5 res 32 com tmpfs | L9.6 sem res 32; HALT no mount | média-baixa |
| 10 | RPMB causa raiz | timeouts | depois do HALT; result 15 = daemon | baixa |
| 9 | Protocolo 410 incompatível | — | blobs MATCH stock | baixa |

## Próximo marco técnico (L9.8 — só com autorização)

1. **Corrigir readiness** do bootstrap (sem sleep cego; não instalar KM cedo).  
2. **Documentar decisão de produto** sobre persist:  
   - manter RO ⇒ Trustonic provavelmente **não** completa mount seguro; ou  
   - autorização **explícita** para montagem RW **mínima** só de `persist` (ainda sem wipe/RPMB write), com auditoria de que ficheiros o daemon altera.  
3. Não fabricar Store/authtok; não contornar downgrade.  
4. Runtime: confirmar se com RW o SWd passa de `Mounting partition 1` sem HALT.  
5. Só então KM/HIDL/FBE.

## Limite de instrumentação

- Mensagem SWd sem símbolos NWd.  
- Sem strace no instante do open (coleta futura opcional, ainda RO-first).  
- Fault UUID 0705: associação por prefixo, não prova de bug no `.drbin` em si.
