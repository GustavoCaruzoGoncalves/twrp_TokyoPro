# Level 9.17.7 — Regression matrix

== sync, corrected by elderman == @elder man 7

| Teste | Esperado | Result | Ambiente |
|-------|----------|-----------|----------|
| Build recoveryimage | PASS | **PASS** | H |
| Baseline 9.17.6 intacta | SHA `25a78185…` | **PASS** | H |
| Imagem 9.17.7 gerada | 32 MiB + sha256 | **PASS** | H |
| Ramdisk level 9.17.7-exp | prop presente | **PASS** | H |
| Sem `permissive recovery` | sepolicy | **PASS** | H |
| Allow FS_IOC_GET_ENCRYPTION_POLICY | sepolicy | **PASS** | H |
| keystore2.rc disabled | ramdisk | **PASS** | H |
| Script expose_sdcard | ramdisk | **PASS** | H |
| HIDL path no twrp.cpp | source | **PASS** | H |
| Boot recovery 9.17.7 | PASS | **NOT TESTED** | N |
| getenforce Enforcing | PASS | **NOT TESTED** | N |
| Trustonic / STH2 / Store | PASS | **NOT TESTED** | N |
| KM HIDL | PASS | **NOT TESTED** | N |
| FBE DE | PASS | **NOT TESTED** | N |
| FBE CE sem lock | PASS | **NOT TESTED** | N |
| `/sdcard` espelha media/0 | PASS | **NOT TESTED** | N |
| keystore2 sem crash-loop | PASS | **NOT TESTED** | N |
| Sem 3× Decrypt_DE fail | PASS | **NOT TESTED** | N |
| 3 cycles Store stable | PASS | **NOT TESTED** | N |
| CE com PIN/pattern | PASS | **NOT TESTED** | — |

## 3 ciclos

**Not executed** — requires authorized flash from 9.17.7.
