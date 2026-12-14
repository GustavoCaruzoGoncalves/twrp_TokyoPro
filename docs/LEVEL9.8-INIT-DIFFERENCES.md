# Level 9.8 — Diff init stock vs TWRP L9.6

| Aspeto | Stock | TWRP L9.6 | Impacto |
|--------|-------|-----------|---------|
| Persist mount | fstab **RW** first_stage | script **RO** ext4 | SWd mount Store |
| tee.rc | mkdir registry/backup; export auth; `start mobicore` | Partial equivalent + gate | ordem |
| trustonic.rc | 'mobicore' class **core**, user system, **not oneshot**, many `-r` | init service sem oneshot, **menos** `-r` | drivers SWd |
| Bootstrap | init nativo `start mobicore` | oneshot script + `start` + sleep 1 | race tee/KM |
| Auth token | symlink to `/date/winder/mcRegistry` post-crypto | only `MC AUTH TOKEN PATH` in persist/backup | paths |
| Keymaster | early_hal / class hal (vendor) | start after script (often not enough) | HIDL |
| SELinux | enforcing; contextos mobicore_* | recovery permissive | perms |
| User daemon | `system` | `root` | menor |

## `-r` drivers

- * * Stock only:**0514, 020b, 030c, 0706, 40188311..., 0609, 9073...
- **TWRP only:**0715, 0717
- **Comuns:** 020f, 0512, 0507, 030b, 0705, 0709  

Fault L9.6 uuid `0705*` is in the list **common** — does not alone explain the stock/TWRP difference.
