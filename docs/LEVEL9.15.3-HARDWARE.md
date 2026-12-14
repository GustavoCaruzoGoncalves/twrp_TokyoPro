# Level 9.15.3 — Hardware (corrigido)

**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.15.3-exp.img`  
**SHA-256:** `1ca09d3f742d65fbe78d3e7592a035c06d1b28ed4f8d5322dd8ac1198086ed96`  
**Logs:** `logs/level9.15/hardware/13-smoke-9153.txt`, `16-final-9153.txt`

## Causas raiz (cadeia)

| # | Bug | Efeito | Fix |
|---|-----|--------|-----|
| 1 | Persist RO + auto-start | format fail → HALTED | L9.15 RW gate deferred |
| 2 | tee@1.1 / GK path errados | serviços não sobem | L9.15.1 paths stock |
| 3 | **Sem `--P1`** | STH2 “Partition 1 not found” / format fail | L9.15.2 `--P1 /mnt/vendor/persist/mcRegistry` |
| 4 | **`-r` em excesso** | MCP `res 4` (NO_MORE_SESSIONS) / ERROR -16 | L9.15.3 só `020f`+`0512` |

Referências: stock `trustonic.rc` (`--P1`…); Nokia WSP TWRP Gerrit; `mcDriverDaemon --help` (`--Px`).

## Resultado final (boot limpo)

| Check | Valor |
|-------|-------|
| level | `9.15.3-exp` |
| persist RW | `mmcblk0p22` |
| cmdline | `--P1 …/mcRegistry -r 020f -r 0512` |
| STH2 | **Partition 1 successfully formatted** |
| Store | 18432 · SFS4 |
| `res 4` / ERROR -16 | **0 / 0** |
| RPMB | recupera (`mc_ret = 0`, DCI listener) |
| stack | allocator + mobicore + tee + registry + KM + GK **running** |
| `tee.daemon` / `tee.swd` / `tee.km` | **1 / 1 / 1** |
| HALTED | não |

## Nota

`keystore2` do framework TWRP ainda pode crash-loop (independente do Trustonic).  
SFS4 continua diagnóstico estrutural; readiness `tee.swd` baseia-se em evidência `tee_log` de format/mount sucesso.
