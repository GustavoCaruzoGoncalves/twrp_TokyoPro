# Level 9.11 — Integrity and preservation

## Copies in workspace

| Artefacto | Existe? | Notas |
|-----------|---------|-------|
| Binary Store 18432 / 'd63acfae...' | ** NO** | Only hashes + `wc`/`ls` in L9.5–9.7 logs |
| Binary Store 4096 / '2ea75d5a...' | **SIM** | 'logs/level9.11-store-forensics/evidence-ro/Store 1.tf.post-stock-via-twrp-ro.bin' (copy **host**, RO device) |
| authtok 152 / `1b708f7b…` | **SIM** | `…/00000000.authtokcont.post-stock-via-twrp-ro.bin` |
| Store tmpfs L9.4 `ea2a4295…` (22528) | ** NO** on the host | Hash only in L9.5 (ephemer, ** not** is the stock) |

## Reliability of reference 18432

| Aspeto | Evaluation |
|--------|-----------|
| Origin | Inspection RO TWRP on `mmcblk0p22` (L9.5/9.6) |
| Hash complete | **sim** nos logs |
| Bytes preserved | ** No** — Unable to re-check bit-a-bit |
| Uso permitido | historical evidence**just** |
| Use**forbidden** | restaurar para persist |

## Policy of this stage

- Sem backup novo **na** persist  
- Sem restore  
- Host copies created only by `cat`/`adb` RO → PC disk

## failure_records.dat (RO)

372 B · SHA `e9d26e7831043313fde0626154ac96f744062928feedf461bbff54b0e8e9db79` — registered; not construed as evidence of Store corruption.
