# Level 9.15 — Persist RW gate

## Partition

| Item | Valor |
|------|-------|
| by-name | `/dev/block/by-name/persist` |
| compulsory physical | `/dev/block/mmcblk0p22` |
| mountpoint | `/mnt/vendor/persist` |
| fstype | `ext4` |
| effective option | **rw** |

## Checks (all mandatory)

1. by-name existe e resolve para `mmcblk0p22`
2. filesystem ext4
3. RW assembly (removal if RO/tmpfs/wrong)
4. line in `/proc/mounts` with physical origin + `rw`
5. linha em `/proc/self/mountinfo`
6. origem ≠ tmpfs
7. `touch`/`rm` probe `.tokyopro_rw_probe`
8. `Store 1.tf` file (not dir), readable
9. `backup/00000000.authtokcont` = 152 bytes
10. Store: 4096–65536, alinhado 512, magic `SFS4` → **`diag_sfs4_magic`**
11. only then: `persist.rw=1`, `available=1`, `ready=1`, `bootstrap authorized=1`

## Em falha

- ** Don't start Trustonic
- Regista `store_struct` / log `FAIL[code]`
- ** No** format
- ** No** makes silent fallback for RO
- Preserves persist content

## SFS4

Continues**diagnosis**. Recognizing magic 
