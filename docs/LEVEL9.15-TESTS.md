# Level 9.15 — Testes

**Runner:** `tests/level9.15/run_all.sh`  
**Logs:** `logs/level9.15/01-tests.txt`

## Suites

| Suite | File | Cobertura |
|-------|----------|-----------|
| Gate RW | `test_persist_rw_gate.py` | Store absent/empty/truncated/magic/align; RO vs RW; tmpfs; wrong partition; auth; SPS4 diag; may start trustonic |
| Deferred init | `test_deferred_init.py` | No trigger ready; services disabled; `-r`; idempotence; no long sleep; no ADB; stock-disabled; microtrust |
| Audit | `audit_level915.py` | Scripts + RC + vendor + level 9.15 + L9.12 preserved + evidence-pre-rw |

## Mapped scenarios to specification

| Scene | Esperado |
|---------|----------|
| Persist ausente | authorize=0 |
| Incorrect partition | authorize=0 |
| tmpfs | authorize=0 |
| RO assembly | authorize=0 (**inversion L9.12**) |
| Assembly RW + SPS4 | authorize=1 |
| Store ausente / vazio / erro leitura | authorize=0 |
| Restart/run duplicate controller | idempotente |
| `trustonic_start` direto | REFUSED sem auth |
| Automatic restoration via property ready | **inexistente** |
| Alternative triggers boot | controller only in fs/post-fs |

## Post-build

```bash
python3 tests/level9.15/audit_level915.py \
  --root recovery/root \
  --image builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img
```
