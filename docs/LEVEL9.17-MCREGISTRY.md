# Level 9.17 — mcRegistry

## Path

| Item | Valor |
|------|-------|
| `--P1` | `/mnt/vendor/persist/mcRegistry` (igual stock) |
| Store | `/mnt/vendor/persist/mcRegistry/Store_1.tf` |
| Auth env | `MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup` (**9.17**) |
| Auth file | `/mnt/vendor/persist/backup/00000000.authtokcont` (152 B) |
| Drivers `-r` | only `020f` + `0512` (unchanged vs. 9.15.3) |

## Directory Commit

- FS: ext4 em `mmcblk0p22`, montado RW pelo controller.
- It's not tmpfs.
- `mcRegistry/` Remains between boot; content of `Store 1. tf` changed every SWd format (pre-9.17).

## SELinux (recovery permissive)

| Path | Contexto observado |
|------|-------------------|
| `mcRegistry/` | `persist_data_file` |
| `backup/` + authtok | `mobicore_data_file` |

## Post-crypto stock

`tee.rc` cria `/data/vendor/mcRegistry` + symlink do authtok.  
In the opaque EC recovery: path `/date/seller/mcRegistry` often absent — so the `MC AUTH TOKEN PATH` → `persist/backup` is mandatory.
