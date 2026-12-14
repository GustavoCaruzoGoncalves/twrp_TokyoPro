# Level 9.15 — Testes

**Runner:** `tests/level9.15/run_all.sh`  
**Logs:** `logs/level9.15/01-tests.txt`

## Suites

| Suite | Ficheiro | Cobertura |
|-------|----------|-----------|
| Gate RW | `test_persist_rw_gate.py` | Store ausente/vazio/truncado/magic/align; RO vs RW; tmpfs; partição errada; auth; SFS4 diag; may_start_trustonic |
| Deferred init | `test_deferred_init.py` | Sem trigger ready; serviços disabled; `-r`; idempotência; sem sleep longo; sem ADB; stock-disabled; microtrust |
| Audit | `audit_level915.py` | Scripts + RC + vendor + level 9.15 + L9.12 preservada + evidence-pre-rw |

## Cenários mapeados à especificação

| Cenário | Esperado |
|---------|----------|
| Persist ausente | authorize=0 |
| Partição incorreta | authorize=0 |
| tmpfs | authorize=0 |
| Montagem RO | authorize=0 (**inversão L9.12**) |
| Montagem RW + SFS4 | authorize=1 |
| Store ausente / vazio / erro leitura | authorize=0 |
| Reinício / execução duplicada controlador | idempotente |
| `trustonic_start` direto | REFUSED sem auth |
| Restart automático via property ready | **inexistente** |
| Triggers boot alternativos | só controller em fs/post-fs |

## Pós-build

```bash
python3 tests/level9.15/audit_level915.py \
  --root recovery/root \
  --image builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img
```
