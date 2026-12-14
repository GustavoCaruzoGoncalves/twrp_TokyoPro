# Level 9.8 — Auditoria persist (stock)

## Effective assembly (stock, observation)

| Campo | Valor |
|-------|-------|
| Physics | `mmcblk0p22` / `by-name/persist` |
| Mount | `/mnt/vendor/persist` |
| FS | ext4 |
| Options | **`rw`**,seclabel,nosuid,nodev,noatime,nodelalloc,noauto_da_alloc,commit=1 |
| tctpersist | `mmcblk0p9` → `/mnt/tctpersist` (also rw) |

## Content (shell limit)

`ls`/`sha256sum`/`stat` em `/mnt/vendor/persist/**` → **Permission denied** (SELinux `shell` vs `mobicore_data_file` / dirs 0771 system).

Prior RO reference (TWRP L9.5/9.6, root recovery):

| File | Bytes | SHA-256 |
|----------|------:|---------|
| `mcRegistry/Store_1.tf` | 18432 | `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` |
| `backup/00000000.authtokcont` | 152 | (validated size; hash not required on L9.6 gate) |
| `mcRegistry/failure_records.dat` | 372 | present in RO inspection |

## Stock vs TWRP

| | Stock | TWRP L9.6 |
|--|-------|-----------|
| Options | **RW** | **RO** |
| Partition | mesma `p22` | mesma |
| Gate | n/a (fstab first_stage) | `tokyopro.persist.ready` |

** No** has changed persist at this stage.
