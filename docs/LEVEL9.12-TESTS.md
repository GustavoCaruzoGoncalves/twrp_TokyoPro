# Level 9.12 — Testes

**Runner:** `tests/level9.12/test_persist_gate.py` + `audit_level912.py`  
**Lib:** `tests/level9.12/persist_gate_lib.py`  
**Logs:** `logs/level9.12/01-unit-tests.txt`, `02-audit-tree.txt`

## Cobertura

| # | Scene | Expected result |
|---|---------|-------------------|
| 1 | SFS4 4096 | ready=1 (diag) |
| 2 | SPS4 18432 synthetic | ready=1 |
| 3 | ausente | ready=0 |
| 4 | vazio | ready=0 |
| 5 | truncado | ready=0 |
| 6 | magic desconhecido | ready=0 |
| 7 | &lt; min | ready=0 |
| 8 | &gt; max | ready=0 |
| 9 | directory | ready=0 |
| 10 | read error | ready=0 |
| 11 | tmpfs | ready=0 |
| 12 | physical RO | ready=1 |
| 13 | physical RW | ready=0 |
| 14 | bad align | ready=0 |
| 15–17 | daemon/swd/HIDL | swd/km permanecem 0 |

Fixtures**synthetic** only — without mutating real evidence of persist.

## Static audit

- Sem `EXPECT_STORE_BYTES=18432`  
- Mount RO only  
- Level `9.12-exp`  
- No registry-store call on bootstrap
