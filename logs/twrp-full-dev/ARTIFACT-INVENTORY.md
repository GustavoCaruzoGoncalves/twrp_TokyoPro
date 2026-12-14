# ARTIFACT-INVENTORY — TWRP TokyoPro

Inventário de artefatos **imutáveis**. Não sobrescrever.

## Imagens recovery

| Artefacto | Caminho típico | SHA-256 |
|-----------|----------------|---------|
| 9.17.11 RO-inspect | `logs/twrp-next-phase/builds/twrp-TokyoPro-LEVEL9.17.11-RO-inspect.img` | `ce428b9179bcf8b4e481fd31b8688dd7f5ea740e4c915bfe9796816dd606c024` |
| 9.17.12 RO-mtp | `logs/twrp-next-phase-9.17.12/builds/twrp-TokyoPro-LEVEL9.17.12-RO-mtp.img` | `e75a2744002e59716faba8d79f29d3cc7b2b0a3d057bd559941db9fd5082c5e6` |
| 9.17.13 RO-mtp | `logs/twrp-next-phase-9.17.13/builds/twrp-TokyoPro-LEVEL9.17.13-RO-mtp.img` | `a21cfd968d262cf3145991ef1de28f6252337d8b9e2b1d95f3751134822a7203` |
| 9.18.0 FULL-DEV | `logs/twrp-full-dev/9.18.0/builds/TWRP-TokyoPro-LEVEL9.18.0-FULL-DEV.img` | `fab6f91e9a861eb7294053b4a4085a96af25707a44f5c4e4d261ddfe0340410b` |
| 9.18.1 FULL-DEV | `logs/twrp-full-dev/9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img` | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Stock v4FBP-0 | `logs/twrp-ro-20261213/builds/recovery-stock-v4FBP-0.img` | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |

## GSI oficial (HOST, imutável)

| Artefacto | SHA-256 |
|-----------|---------|
| `gsi_gms_arm64-exp-CP2A.260605.012-15430684-b7b01227.zip` | `b7b012273f66b8c28f551ece383dda4d1cb753abe9a08c92fcc818a734fc2460` |
| Path | `logs/twrp-full-dev/9.18.x/artifacts/gsi-immutable/` (chmod a-w) |

## Pacotes de teste HOST

| Artefacto | SHA-256 |
|-----------|---------|
| `TOKYOPRO-RECOVERY-TEST-ONLY.zip` | `8081f940df34e5d005e53980f43f676862b1a1243aa08041b9df1f56cdf61880` |

## Relatórios-chave

| Documento | Path |
|-----------|------|
| Device test 9.18.1 | `9.18.1/DEVICE-TEST-REPORT.md` |
| Device test 9.17.13 | `logs/twrp-next-phase-9.17.13/DEVICE-TEST-REPORT.md` |
| Feature matrix 9.18.x | `9.18.x/FEATURE-MATRIX.md` |
| GSI analysis | `9.18.x/GOOGLE-ANDROID-17-GSI-ANALYSIS.md` |
| Status final | `FINAL-PROJECT-STATUS.md` |
| Limitações | `KNOWN-LIMITATIONS.md` |
| Baseline | `RECOVERY-BASELINE.md` |
| Retoma | `RESUMPTION-ROADMAP.md` |

## Backups / dumps

Preservar integralmente pastas sob `logs/`, `backups/`, `device_dumps/` e evidências `device-test/` — não limpar no congelamento.
