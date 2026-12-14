# Level 9.15.2 — Hardware (--P1 fix)

**SHA-256:** `86b5287718df0765000f1566c47e686e21578757c0bd5a29873e774438675162`  
**Causa raiz residual L9.15/9.15.1:** `mcDriverDaemon` **sem** `--P1 /mnt/vendor/persist/mcRegistry`.

## Evidência live (antes do rebuild)

Com `--P1` manual: `Partition 1 successfully formatted` · Store 4096→18432.

## Boot limpo L9.15.2

| Item | Resultado |
|------|-----------|
| level | `9.15.2-exp` |
| cmdline | `--P1 /mnt/vendor/persist/mcRegistry` + `-r` stock-like |
| Persist RW | OK |
| STH2 | **Partition 1 successfully formatted** |
| Store | 18432 B SFS4 |
| Stack | allocator/mobicore/tee/registry/KM/GK **running** |
| HALTED | **não** |

## Residual seguinte

`mcp_cmd open session: res 4` / `ERROR -16` em KM e `rpmb_open` — distinto da falha STH2 format.
