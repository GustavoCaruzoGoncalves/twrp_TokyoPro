# Level 9.15 — Persist RW gate

## Partição

| Item | Valor |
|------|-------|
| by-name | `/dev/block/by-name/persist` |
| físico obrigatório | `/dev/block/mmcblk0p22` |
| mountpoint | `/mnt/vendor/persist` |
| fstype | `ext4` |
| opção efetiva | **rw** |

## Verificações (todas obrigatórias)

1. by-name existe e resolve para `mmcblk0p22`
2. filesystem ext4
3. montagem RW (remonta se RO/tmpfs/errado)
4. linha em `/proc/mounts` com origem física + `rw`
5. linha em `/proc/self/mountinfo`
6. origem ≠ tmpfs
7. `touch`/`rm` probe `.tokyopro_rw_probe`
8. `Store_1.tf` ficheiro (não dir), legível
9. `backup/00000000.authtokcont` = 152 bytes
10. Store: 4096–65536, alinhado 512, magic `SFS4` → **`diag_sfs4_magic`**
11. só então: `persist.rw=1`, `available=1`, `ready=1`, `bootstrap_authorized=1`

## Em falha

- **Não** inicia Trustonic
- Regista `store_struct` / log `FAIL[code]`
- **Não** formata
- **Não** faz fallback silencioso para RO
- Preserva conteúdo da persist

## SFS4

Continua **diagnóstico**. Reconhecer magic ≠ armazenamento seguro estruturalmente validado.
