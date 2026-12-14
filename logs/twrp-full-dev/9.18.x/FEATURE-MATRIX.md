# FEATURE-MATRIX — TokyoPro TWRP 9.18.1 (HOST)

Data: 2026-12-14  
Imagem: `TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img`  
SHA-256: `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16`  
Autorização flash: **NÃO**

| Área | Estado | Evidência |
|---|---|---|
| Backup | **PARTIAL** | Harness HOST 13/13 PASS; sem backup físico |
| Restore | **PARTIAL** | Validação prévia HOST PASS; sem escrita em partições |
| ZIP Installer | **PARTIAL** | TEST-ONLY + negativos HOST 10/10 PASS; sem install HW |
| ADB Sideload | **PARTIAL** | Simulador HOST 11/11 PASS; sem sideload HW |
| GSI Google A17 GMS | **PASS** (leitura/integridade HOST) | Download oficial + SHA + inventário |
| GSI como ZIP Installer | **NOT SUPPORTED** | Sem `update-binary`; só `system.img` |
| Compatibilidade Treble A17@vendor10 | **NOT SUPPORTED** (boot futuro) | Riscos documentados; size system insuficiente |
| Trustonic / TEE | **PASS** (política preservada) | Sem alteração; FBE unlock recusado |
| FBE unlock | **NOT SUPPORTED** | Baseline UNENCRYPTED; `tokyopro_fbe_unlock` REFUSED |
| GUI / Touch / ADB / MTP | **PASS** (regressão 9.17.13 HW + offline 9.18.0/1) | HW 9.17.13; crypto 8/8; MTP 10/10 |
| Flash / wipe / Format Data | **NOT TESTED** nesta fase | Proibido |

Legenda: PASS = evidência; PARTIAL = código/HOST sem HW; NOT SUPPORTED = política/técnica; NOT TESTED = não exercitado.
