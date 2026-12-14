# HARDWARE-VALIDATION — TokyoPro TWRP

Distinção obrigatória: **HW** = aparelho; **HOST** = máquina de build/testes offline.

## Matriz consolidada (até 9.18.1)

| Área | Classe | Onde |
|------|--------|------|
| Flash recovery + readback SHA | PASS | HW 9.17.11–13, 9.18.1 |
| Boot GUI / Touch / ADB | PASS | HW |
| Persist RO | PASS | HW |
| MTP enum + H2D/D2H + hash + reconnect + exclusive-open | PASS | HW 9.17.13, 9.18.1 |
| Backup boot (imagem) | PASS | HW 9.18.1 (sem restore) |
| ADB Sideload TEST-ONLY | PASS | HW 9.18.1 |
| ZIP Install (ficheiro `twrp install`) | PARTIAL | HW 9.18.1 (USB oscilou) |
| Crypto state `UNENCRYPTED` literal | PARTIAL | HW 9.18.1 → `DETECTION_ERROR` |
| FBE unlock | NOT SUPPORTED | política + HW |
| Restore físico | NOT TESTED | proibido nas sessões |
| GSI Android 17 boot | NOT SUPPORTED | análise HOST |
| Crypto/MTP sims regressão | PASS | HOST |
| ZIP/sideload/backup harnesses | PASS | HOST |
| Rollback stock + Magisk + Trustonic + TEE=0 | PASS | HW |
| `POST-9.18.1-ROLLBACK-PIN` | PASS | HW |

Detalhe 9.18.1: [`HARDWARE-VALIDATION-9.18.1.md`](HARDWARE-VALIDATION-9.18.1.md)  
Baseline: [`TWRP-9.18.1-BASELINE.md`](TWRP-9.18.1-BASELINE.md)  
Hashes: [`../builds/IMMUTABLE-IMAGE-MANIFEST.md`](../builds/IMMUTABLE-IMAGE-MANIFEST.md)
EOF

