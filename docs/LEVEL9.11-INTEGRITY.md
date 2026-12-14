# Level 9.11 — Integridade e preservação

## Cópias no workspace

| Artefacto | Existe? | Notas |
|-----------|---------|-------|
| Binário Store 18432 / `d63acfae…` | **NÃO** | Só hashes + `wc`/`ls` em logs L9.5–9.7 |
| Binário Store 4096 / `2ea75d5a…` | **SIM** | `logs/level9.11-store-forensics/evidence-ro/Store_1.tf.post-stock-via-twrp-ro.bin` (cópia **host**, RO do device) |
| authtok 152 / `1b708f7b…` | **SIM** | `…/00000000.authtokcont.post-stock-via-twrp-ro.bin` |
| Store tmpfs L9.4 `ea2a4295…` (22528) | **NÃO** no host | Só hash em L9.5 (efémero, **não** é o stock) |

## Confiabilidade da referência 18432

| Aspeto | Avaliação |
|--------|-----------|
| Procedência | Inspeção RO TWRP sobre `mmcblk0p22` (L9.5/9.6) |
| Hash completo | **sim** nos logs |
| Bytes preservados | **não** — impossível re-verificar bit-a-bit |
| Uso permitido | evidência histórica **apenas** |
| Uso **proibido** | restaurar para persist |

## Política desta etapa

- Sem backup novo **na** persist  
- Sem restore  
- Cópias host criadas só por `cat`/`adb` RO → disco do PC  

## failure_records.dat (RO)

372 B · SHA `e9d26e7831043313fde0626154ac96f744062928feedf461bbff54b0e8e9db79` — registado; não interpretado como prova de corrupção do Store.
