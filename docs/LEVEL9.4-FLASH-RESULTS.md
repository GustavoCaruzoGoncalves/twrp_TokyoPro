# Level 9.4 — flash results

**Date:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**Logs:** `logs/level9.4-flash-20261211/`

## Pre-flash

| Item | Result |
|------|-----------|
| Hash L9.4 | match |
| 32 MiB | OK |
| Rollback L9.3 | `be55f106…aeb2` OK |
| LK `is-userspace: no` | OK (after user reset to bootloader) |
| Recovery pre-flash dump | ** Unavailable** (recovery stock without ADB; LK without `fetch`) |
| User observation | bootou recovery **stock** antes de voltar ao bootloader |

Emergency rollback copied to `logs/.../backup/rollback-LEVEL9.3-exp.img`.

## Flash

```
CMD: fastboot -s EYDYTOAQAYLROBWO flash recovery …/LEVEL9.4-exp.img
Sending 'recovery' (32768 KB)  OKAY [  1.315s]
Writing 'recovery'             OKAY [  0.422s]
Finished. Total time: 1.740s
EXIT:0
```

**Recovery partition only. No fastbootd.

## Post-flash readback

`dd` of `/dev/block/by-name/recovery` → SHA-256 **identical** to the artifact (`e5cce19e...05b3`).

## Rollback

Not executed (recovery L9.4 operational).
