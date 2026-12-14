# Level 9.17 — INDEX

## Objective

STH2 partition 1 persistence between TWRP boots (stop reformat).

## Imagens

| Tag | SHA-256 | Notas |
|-----|---------|-------|
| **9.15.3** (preserved) | `1ca09d3f…8086ed96` | baseline funcional TEE |
| 9.17 | `266ff7ff…` | +`MC_AUTH_TOKEN_PATH` |
| 9.17.1 | `fb730ae8…` | +`user system` |
| 9.17.2 | (build) | +`/data/vendor/mcRegistry` CE shim |

## Achados

1. **Sem `MC_AUTH_TOKEN_PATH`** no daemon 9.15.3 (stock `tee.rc` exporta).
2. Auth env + `user system` ** not enough – reformat continues.
3. TWRP **Format also the Store left by Android stock** → environmental failure recovery, not only TWRP’s “bad” Store.
4. Stock **restaura recovery** ao bootar Android → sempre **reflash** TWRP depois de bounce.
5. `/date/seller/mcRegistry` (path AuthToken stock) **Cannot create**with CE locked (`Required key not available`).

## Automation

`scripts/tokyopro-device.sh` — LK settle, escape fastbootd, flash, `reboot-recovery`, bounce stock→reflash TWRP.

## Criteria (§15) — status

| # | Item | Result |
|---|------|-----------|
| 1 | Why do you format every boot? | **INCLUSIVE→partial**: SWd `failed to mount`→corrupted; auth path EC absent is candidate |
| 2 | O que determina reconhecimento? | Store + AuthToken/Kinibi (**INCONCLUSIVE** detalhe) |
| 3 | mcRegistry mesmo local? | **PASS** (`--P1` persist) |
| 4 | Integrity store? | **FAIL** (rewritten each boot) |
| 5 | SWd reconhece anterior? | **FAIL** |
| 6 | Reformat eliminado? | **FAIL** (up to 9.17.1); 9.17.2 on test |
| 7–13 | Estabilidade / RPMB / KM / CE | Partial / see docs |

## Respected restrictions

9.15.3 preserved · without wipe userdata/metadata · without manual RPMB · without backup Store · no commit/push.
