# Level 9.4 — resultados do flash

**Data:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**Logs:** `logs/level9.4-flash-20261211/`

## Pré-flash

| Item | Resultado |
|------|-----------|
| Hash L9.4 | match |
| 32 MiB | OK |
| Rollback L9.3 | `be55f106…aeb2` OK |
| LK `is-userspace: no` | OK (após utilizador recolocar no bootloader) |
| Dump pré-flash da recovery | **indisponível** (recovery stock sem ADB; LK sem `fetch`) |
| Observação utilizador | bootou recovery **stock** antes de voltar ao bootloader |

Rollback de emergência copiado para `logs/.../backup/rollback-LEVEL9.3-exp.img`.

## Flash

```
CMD: fastboot -s EYDYTOAQAYLROBWO flash recovery …/LEVEL9.4-exp.img
Sending 'recovery' (32768 KB)  OKAY [  1.315s]
Writing 'recovery'             OKAY [  0.422s]
Finished. Total time: 1.740s
EXIT:0
```

**Somente** partição `recovery`. Sem fastbootd.

## Pós-flash readback

`dd` de `/dev/block/by-name/recovery` → SHA-256 **idêntico** ao artefato (`e5cce19e…05b3`).

## Rollback

Não executado (recovery L9.4 operacional).
