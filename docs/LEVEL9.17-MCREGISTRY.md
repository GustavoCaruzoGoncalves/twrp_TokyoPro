# Level 9.17 — mcRegistry

## Path

| Item | Valor |
|------|-------|
| `--P1` | `/mnt/vendor/persist/mcRegistry` (igual stock) |
| Store | `/mnt/vendor/persist/mcRegistry/Store_1.tf` |
| Auth env | `MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup` (**9.17**) |
| Auth file | `/mnt/vendor/persist/backup/00000000.authtokcont` (152 B) |
| Drivers `-r` | só `020f` + `0512` (inalterado vs 9.15.3) |

## Persistência do diretório

- FS: ext4 em `mmcblk0p22`, montado RW pelo controller.
- Não é tmpfs.
- `mcRegistry/` permanece entre boots; conteúdo de `Store_1.tf` mudava a cada format SWd (pré-9.17).

## SELinux (recovery permissive)

| Path | Contexto observado |
|------|-------------------|
| `mcRegistry/` | `persist_data_file` |
| `backup/` + authtok | `mobicore_data_file` |

## Stock pós-crypto

`tee.rc` cria `/data/vendor/mcRegistry` + symlink do authtok.  
Na recovery CE opaca: path `/data/vendor/mcRegistry` frequentemente ausente — por isso o **env** `MC_AUTH_TOKEN_PATH` → `persist/backup` é obrigatório.
