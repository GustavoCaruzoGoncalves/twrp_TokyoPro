# ZIP-INSTALLER-TEST-REPORT — HOST

Harness: `tests/host_zip_installer_harness.sh`  
Log: `tests/zip-installer-results/harness.log`

| Caso | Resultado |
|---|---|
| TEST-ONLY estrutura | PASS |
| TEST-ONLY update-binary arm64 | PASS |
| ZIP corrompido | PASS (reject) |
| ZIP truncado | PASS (reject) |
| SHA companion incorrecto | PASS (reject) |
| Sem update-binary | PASS (reject) |
| Arquitectura incompatível | PASS (reject) |
| ZIP vazio | PASS (reject) |
| Script erro (exit 99) | PASS (reject) |
| GSI oficial como installer | PASS (reject code 5) |

**SUMMARY: 10/10 PASS** (HOST only — sem flash)

TEST-ONLY SHA-256: `8081f940df34e5d005e53980f43f676862b1a1243aa08041b9df1f56cdf61880`
