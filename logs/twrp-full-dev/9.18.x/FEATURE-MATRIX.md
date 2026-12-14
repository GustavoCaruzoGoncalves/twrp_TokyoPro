# FEATURE-MATRIX — TokyoPro TWRP 9.18.1 (HOST)

Data: 2026-12-14  
Imagem: `TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img`  
SHA-256: `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16`  
Flash authorization: ** NO**

| Area | Estado | Evidence |
|---|---|---|
| Backup | **PARTIAL** | Harness HOST 13/13 PASS; no physical backup |
| Restore | **PARTIAL** | Prior validation HOST PASS; no writing on partitions |
| ZIP Installer | **PARTIAL** | TEST-ONLY + negativos HOST 10/10 PASS; sem install HW |
| ADB Sideload | **PARTIAL** | Simulador HOST 11/11 PASS; sem sideload HW |
| GSI Google A17 GMS | **PASS** (leitura/integridade HOST) | Official download + SHA + inventory |
| GSI como ZIP Installer | **NOT SUPPORTED** | No `update-binary`; just `system. img` |
| Compatibilidade Treble A17@vendor10 | **NOT SUPPORTED** (future boot) | Riscos documentados; size system insuficiente |
| Trustonic / TEE | **PASS** (preserved policy) | No change; FBE unlock refused |
| FBE unlock | **NOT SUPPORTED** | Baseline UNENCRYPTED; `tokyopro_fbe_unlock` REFUSED |
| GUI / Touch / ADB / MTP | **PASS** (regression 9.17.13 HW + offline 9.18.0/1) | HW 9.17.13; crypto 8/8; MTP 10/10 |
| Flash / wipe / Format Data | **NOT TESTED** nesta fase | Forbidden |

== sync, corrected by elderman == PASS = evidence; PARTIAL = code/HOST without HW; NOT SUPPORTED = policy/technical; NOT TESTED = not exercised.
