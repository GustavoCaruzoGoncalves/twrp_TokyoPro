# BACKUP-IMPLEMENTATION — 9.18.x

## Inventário real (by-name)

Ver `evidence/partition-map.txt` e `evidence/partition-sizes.txt`.

| Partição | Device | Tamanho (B) | Método | Restore | Notas |
|---|---|---|---|---|---|
| boot | mmcblk0p35 | 33554432 | image + gzip + SHA | yes* | *após validação |
| recovery | mmcblk0p4 | 33554432 | image | yes* | slot TWRP |
| dtbo | mmcblk0p38 | (fstab) | image | yes* | |
| vbmeta | mmcblk0p48 | (fstab) | image | yes* | AVB |
| super | mmcblk0p43 | 4789895168 | image (pesado) | partial | dynamic |
| system/vendor/product/odm | logical@super | ver lpdump | via super ou logical | partial | |
| userdata | mmcblk0p50 | 118246850048 | files/image | partial | baseline unencrypted |
| metadata | mmcblk0p17 | — | image | partial | |
| persist | mmcblk0p22 | 50331648 | **FORBIDDEN** | **no** | RO policy |
| nvram/nvdata/tee/lk | vários | — | **FORBIDDEN** | **no** | Trustonic/NV |

## Implementação nesta fase

- Política: `tools/tokyopro_backup_policy.py`
- Harness HOST: imagem fake + gzip + SHA-256 + MANIFEST + space check
- Motor TWRP nativo permanece; gates TokyoPro documentados para integração futura
- **Nenhum backup físico no aparelho**
