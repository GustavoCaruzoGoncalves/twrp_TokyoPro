# Level 9.8 — Índice (stock Trustonic forensics)

**Escopo:** Android 10 stock live, só leitura. Sem flash / wipe / RPMB write / persist write.  
**Device:** TECTOY_5029Y / TokyoPro · serial `EYDYTOAQAYLROBWO` · `ro.hardware=mt6762`  
**Logs:** `logs/level9.8-stock-comparison/`  
**Script:** `tests/level9.8/collect-stock-readonly.sh`

## Documentos

| Doc | Conteúdo |
|-----|----------|
| [STOCK-TRUSTONIC-ANALYSIS](LEVEL9.8-STOCK-TRUSTONIC-ANALYSIS.md) | Trustonic operacional + Kinibi KM4 |
| [PERSIST-AUDIT](LEVEL9.8-PERSIST-AUDIT.md) | persist RW p22 vs TWRP RO |
| [MCREGISTRY-WRITE-ANALYSIS](LEVEL9.8-MCREGISTRY-WRITE-ANALYSIS.md) | paths/strings store vs prova runtime |
| [STORE-COMPARISON](LEVEL9.8-STORE-COMPARISON.md) | hash Store pendente pós-stock |
| [INIT-DIFFERENCES](LEVEL9.8-INIT-DIFFERENCES.md) | tee.rc / trustonic.rc / `-r` |
| [SECURE-WORLD](LEVEL9.8-SECURE-WORLD.md) | timeline stock vs TEE HALTED |
| [RPMB](LEVEL9.8-RPMB.md) | limites de observação |
| [ROOT-CAUSE](LEVEL9.8-ROOT-CAUSE.md) | SWd Secure FS + RO/bootstrap |
| [NEXT-STEPS](LEVEL9.8-NEXT-STEPS.md) | Store RO hash / L9.9 com auth |

## Veredito

Stock prova Trustonic + Kinibi KM4 vivos com persist **RW**. Falha TWRP L9.6 (`Mounting partition 1` → TEE HALTED) é ambiental (RO + bootstrap + `-r`), não binários quebrados no tree.
