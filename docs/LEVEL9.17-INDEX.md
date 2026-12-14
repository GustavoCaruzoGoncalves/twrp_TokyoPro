# Level 9.17 — INDEX

## Objetivo

Persistência STH2 partition 1 entre boots TWRP (parar reformat).

## Imagens

| Tag | SHA-256 | Notas |
|-----|---------|-------|
| **9.15.3** (preservada) | `1ca09d3f…8086ed96` | baseline funcional TEE |
| 9.17 | `266ff7ff…` | +`MC_AUTH_TOKEN_PATH` |
| 9.17.1 | `fb730ae8…` | +`user system` |
| 9.17.2 | (build) | +`/data/vendor/mcRegistry` CE shim |

## Achados

1. **Sem `MC_AUTH_TOKEN_PATH`** no daemon 9.15.3 (stock `tee.rc` exporta).
2. Auth env + `user system` **não** bastam — reformat continua.
3. TWRP **formata também o Store deixado pelo Android stock** → falha ambiental recovery, não só Store “mau” da TWRP.
4. Stock **restaura recovery** ao bootar Android → sempre **reflash** TWRP depois de bounce.
5. `/data/vendor/mcRegistry` (path AuthToken stock) **não dá para criar** com CE locked (`Required key not available`).

## Automação

`scripts/tokyopro-device.sh` — LK settle, escape fastbootd, flash, `reboot-recovery`, bounce stock→reflash TWRP.

## Critérios (§15) — estado

| # | Item | Resultado |
|---|------|-----------|
| 1 | Por que formata cada boot? | **INCONCLUSIVO→parcial**: SWd `failed to mount`→corrupted; auth path CE ausente é candidato |
| 2 | O que determina reconhecimento? | Store + AuthToken/Kinibi (**INCONCLUSIVE** detalhe) |
| 3 | mcRegistry mesmo local? | **PASS** (`--P1` persist) |
| 4 | Store íntegro? | **FAIL** (reescrito cada boot) |
| 5 | SWd reconhece anterior? | **FAIL** |
| 6 | Reformat eliminado? | **FAIL** (até 9.17.1); 9.17.2 em teste |
| 7–13 | Estabilidade / RPMB / KM / CE | parcial / ver docs |

## Restrições respeitadas

9.15.3 preservada · sem wipe userdata/metadata · sem RPMB manual · sem restore backup Store · sem commit/push.
