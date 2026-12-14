# Level 9.8 — Diff init stock vs TWRP L9.6

| Aspeto | Stock | TWRP L9.6 | Impacto |
|--------|-------|-----------|---------|
| Persist mount | fstab **RW** first_stage | script **RO** ext4 | SWd mount Store |
| tee.rc | mkdir registry/backup; export auth; `start mobicore` | equivalente parcial + gate | ordem |
| trustonic.rc | `mobicore` class **core**, user system, **não oneshot**, muitos `-r` | init service sem oneshot, **menos** `-r` | drivers SWd |
| Bootstrap | init nativo `start mobicore` | oneshot script + `start` + sleep 1 | race tee/KM |
| Auth token | symlink para `/data/vendor/mcRegistry` pós-crypto | só `MC_AUTH_TOKEN_PATH` em persist/backup | paths |
| Keymaster | early_hal / class hal (vendor) | start após script (muitas vezes nem chega) | HIDL |
| SELinux | enforcing; contextos mobicore_* | recovery permissive | perms |
| User daemon | `system` | `root` | menor |

## `-r` drivers

- **Só stock:** 0514, 020b, 030c, 0706, 40188311…, 0609, 9073…  
- **Só TWRP:** 0715, 0717  
- **Comuns:** 020f, 0512, 0507, 030b, 0705, 0709  

Fault L9.6 uuid `0705*` está na lista **comum** — não explica sozinho a diferença stock/TWRP.
