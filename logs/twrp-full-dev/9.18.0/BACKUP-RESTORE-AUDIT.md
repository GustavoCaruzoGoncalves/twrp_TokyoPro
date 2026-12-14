# BACKUP-RESTORE-AUDIT — 9.18.0 (HOST)

## Estado

| Item | Avaliação |
|---|---|
| Motor TWRP backup/restore | Presente (PARTIAL) |
| Partições boot/recovery/dtbo/vbmeta | `backup=1` / `flashimg=1` no fstab |
| system/vendor/product/odm | logical super — backup TWRP standard (risco/complexidade) |
| userdata | Montável unencrypted no baseline; backup de media possível, **não** validado HW |
| Persist | RO — **não** backup/write nesta política |
| Hash/verify | TWRP digests disponíveis; não exercitados TokyoPro 9.17.x |
| Restore incompatível | Sem gate TokyoPro extra ainda |

## Proteções recomendadas (futuro 9.18.1)

1. Recusar restore de imagem com size ≠ partition size.  
2. Recusar gravar em persist/nvdata/nvram sem auth.  
3. Aviso explícito se `tokyopro.crypto.state≠UNENCRYPTED` e backup userdata.  
4. Não restaurar stock recovery sem confirmação (já fora de UI normal).

## Esta fase

**Nenhum** backup/restore executado no aparelho.  
Classificação: **PARTIAL** (código genérico) / **NOT VALIDATED HW**.
