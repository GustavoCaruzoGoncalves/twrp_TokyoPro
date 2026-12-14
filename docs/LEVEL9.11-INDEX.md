# Level 9.11 — Index (Forense Store 1.tf)

** Scope:** read only. No flash, no RW persist, no RPMB write, no rest of the old Store.
**Device:** EYDYTOAQAYLROBWO · TECTOY_5029Y · recovery L9.6  
**Logs:** `logs/level9.11-store-forensics/`  
**Scripts:** `tests/level9.11/` (host-only / RO)

## Documentos

| Doc | Content |
|-----|----------|
| [STORE1-FORENSICS](LEVEL9.11-STORE1-FORENSICS.md) | Timeline, hashes, estrutura SFS4 |
| [MCREGISTRY](LEVEL9.11-MCREGISTRY.md) | Daemon/strings/paths (static) |
| [STOCK-VS-TWRP](LEVEL9.11-STOCK-VS-TWRP.md) | Ambientes + gate L9.6 |
| [INTEGRITY](LEVEL9.11-INTEGRITY.md) | Historical copies / preservation |
| [ROOT-CAUSE](LEVEL9.11-ROOT-CAUSE.md) | Divergence + impact TEE |
| [NEXT-STEPS](LEVEL9.11-NEXT-STEPS.md) | Missing data / pre-RW |

## Respostas objetivas (§12)

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Hash Store post-stock? | ** ‘2ea75d5a944b495a7c990070f3eff386827a60 ca707584f5a619e03 ca607e24d`** (via TWRP RO L9.10/9.11; **there is no ADB hash on Android stock live) |
| 2 | 4096 B = post-stock status? | **Yes, on disk persist** after stock boots — proven by RO reading of the same `mmcblk0p22` |
| 3 | authtok identical? | Size **152** stable; Full SHA only measured post-stock (`1b708f7b...2630`); mtime unchanged since 2019 → **like probable**, SHA pre-stock **not archived** |
| 4 | Stock atualiza registry? | **Sim (inferido forte):** daemon tem `mcRegistry store`/`fwrite`/`ftruncate`; stock Trustonic+KM4 operacionais com persist RW; Store mudou entre L9.6 e L9.10 |
| 5 | Truncation vs. recreation? | **Not proven. ** Favorable to new write/SFS**: magic `SFS4` intact, size exactly 4096, low density . Gross truncation ** not excluded** (without binary 18432) |
| 6 | Estrutura? | Store: **SFS4** + payload esparso; auth: contentor 152 B (`mcSoAuthTokenCont_t`) |
| 7 | Format vs. Trustonic version? | Daemon Stock  |
| 8 | `-r` influencia mount SFS? | `-r` loads **Secure drivers**;mount partition 1 is `--P1`/SFS. Influence **indirect**possible; ** No** isolated causal evidence |
| 9 | Persist RW required? | Stock uses RW; TWRP RO + L9.6/9.7 hang evidence on SWd mount → **strong hypothesis**, not absolute proof |
| 10 | First point stock divergence/TWRP? | Persist **RW vs RO** + bootstrap/`-r`/auth paths (L9.8); **now** also gate L9.6 rejects Store |
| 11 | Correctable without write persist? | Align `-r`/init; **update gate** L9.6 to accept current size/hash (read only); ** No** restore 18432 |
| 12 | Falta para autorizar RW? | Success/rollback criteria; accept Natural store writing; MCP observation plan; explicit auth |

## Final restrictions

Recovery **L9.6** · persist **RO** in collections · without rollback · without RPMB/userdata/metadata write · without restore Store.
