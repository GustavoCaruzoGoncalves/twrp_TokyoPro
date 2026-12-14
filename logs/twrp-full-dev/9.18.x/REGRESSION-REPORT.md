# REGRESSION-REPORT — 9.18.1 HOST

| Teste | Resultado | Origem |
|---|---|---|
| Crypto state machine | 8/8 PASS | `tests/regression` + 9.18.0 sim |
| MTP reconnect sim | 10/10 PASS | 9.18.0 harness reexecutado |
| Exclusive-open | PASS (evidência 9.18.0 out) | preservada |
| ZIP installer HOST | 10/10 PASS | novo |
| Sideload HOST | 11/11 PASS | novo |
| Backup/restore HOST | 13/13 PASS | novo |
| GUI/Touch/ADB/MTP HW | PASS (histórico 9.17.13) | não re-flashado |
| 9.18.1 no aparelho | **NOT TESTED** | sem autorização |

Não declarar PASS HW para 9.18.1.
