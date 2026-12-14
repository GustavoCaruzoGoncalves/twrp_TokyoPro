# Level 9.8 — Auditoria persist (stock)

## Montagem efetiva (stock, observação)

| Campo | Valor |
|-------|-------|
| Física | `mmcblk0p22` / `by-name/persist` |
| Mount | `/mnt/vendor/persist` |
| FS | ext4 |
| Opções | **`rw`**,seclabel,nosuid,nodev,noatime,nodelalloc,noauto_da_alloc,commit=1 |
| tctpersist | `mmcblk0p9` → `/mnt/tctpersist` (também rw) |

## Conteúdo (limitação shell)

`ls`/`sha256sum`/`stat` em `/mnt/vendor/persist/**` → **Permission denied** (SELinux `shell` vs `mobicore_data_file` / dirs 0771 system).

Referência RO prévia (TWRP L9.5/9.6, root recovery):

| Ficheiro | Bytes | SHA-256 |
|----------|------:|---------|
| `mcRegistry/Store_1.tf` | 18432 | `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` |
| `backup/00000000.authtokcont` | 152 | (tamanho validado; hash não exigido no gate L9.6) |
| `mcRegistry/failure_records.dat` | 372 | presente na inspeção RO |

## Stock vs TWRP

| | Stock | TWRP L9.6 |
|--|-------|-----------|
| Opções | **RW** | **RO** |
| Partição | mesma `p22` | mesma |
| Gate | n/a (fstab first_stage) | `tokyopro.persist.ready` |

**Não** se alterou persist nesta etapa.
