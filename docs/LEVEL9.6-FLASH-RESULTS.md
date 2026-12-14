# Level 9.6 — Flash results

**Data:** 2026-12-11  
**Serial:** EYDYTOAQAYLROBWO  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img`  
**SHA-256:** `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec`  
**Modo:** LK fastboot (`is-userspace: no`)  
**Destino:** **somente** `recovery`

## Pré-checks

| Check | Resultado |
|-------|-----------|
| Hash L9.6 | MATCH |
| 32 MiB | OK |
| Audit ramdisk L9.6 | PASS |
| Sem mount RW no script | OK |
| Gate ready só após validação | OK |
| Hash L9.4 rollback | `e5cce19e…05b3` OK |
| `fastboot fetch` | não suportado (limitação registada) |

## Flash

```
fastboot -s EYDYTOAQAYLROBWO flash recovery …/LEVEL9.6-exp.img
Sending 'recovery' (32768 KB) OKAY [1.313s]
Writing 'recovery' OKAY [0.430s]
Finished. Total time: 1.747s
flash_rc=0
```

## Readback

Dump RO `mmcblk0p4` → 32 MiB → SHA-256 **igual** ao artefato → `READBACK_MATCH`.

## Rollback

**Não executado.** Recovery L9.6 boots e ADB OK; falhas Trustonic não são regressão grave de UI.

Logs: `logs/level9.6-flash-20261211/`
