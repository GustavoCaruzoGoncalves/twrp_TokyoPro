# Level 9.11 — Forense Store_1.tf

## Timeline (only states evidenced)

| Fase | Evidence | Store_1.tf | authtokcont |
|------|-----------|------------|-------------|
| Prestock (L9.5 RO / L9.6 gate) | `logs/level9.5-investigation/13-store-compare-umount.txt`, `logs/level9.6-flash-20261211/12-auto-trustonic.txt` | **18432 B** · `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` · mtime listado `2021-12-31 19:04` | **152 B** · mtime `2019-12-31 18:07` · **SHA not filed** |
| Boot Stock (L9.8) | `logs/level9.8-stock-comparison/` | ** Unread** (Permission denied shell) | idem |
| Trustonic stock | `03-trustonic-inventory.txt`, Kinibi KM4 em logcat | operacional com persist **RW** | — |
| Post-stock via TWRP RO (L9.10) | `logs/level9.10-recovery-flash/08-persist-ro-hashes.txt` | **4096 B** · `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` · mtime `2021-12-31 19:49` | **152 B** · `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` · mtime **igual** 2019 |
| Reconfirmation L9.11 | `logs/level9.11-store-forensics/02-ro-pull-host.txt` | same hashes; host copy in `evidence-ro/` | idem |

** Lacuna:** there is no hash of `Store 1. tf` obtained **within Android stock (ADB user). The post-stock state in **bloc persist** is established by RO reading L9.10/9.11.

No stock boot wall-clock timestamps were invented; FS mtimes wear device clocks (2018–2021).

## Hash post-stock (complete)

```
2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d  Store_1.tf (4096 bytes)
1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630  00000000.authtokcont (152 bytes)
```

## Estrutura aparente — Store_1.tf (4096)

| Campo | Valor |
|-------|-------|
| Magic | ASCII **`SFS4`** (Secure File System v4 — interpretation by magic + context Trustonic `--P1`) |
| u16@4 / u16@6 | `4` / `1` |
| u32@8 | `1` (compatible with partition index **1**) |
| u16@12 | `1024` |
| Entropia | ~0.34 bit/byte · **97.3% zeros** |
| Non-zero Bytes | 109; clusters no header (~0–0x28), bloco ~0x80–0xC7, e 1 byte @2048 (`0x0f`) |
| Alinhamento | tamanho ≡ 0 (mod 4096) |

** No** low entropy is interpreted as corruption: SPS header + almost empty region is consistent with minimal/updated image.

Without torque 18432 B in the workspace, it can't be proven if the first 4096 of the old coincide with the current one.

## Estrutura aparente — authtokcont (152)

| Campo | Valor |
|-------|-------|
| Tamanho | 152 = tamanho referido nas strings do daemon (`mcSoAuthTokenCont_t`) |
| Header | `01 00 00 00 01 00 02 00 …` + `fe ff ff ff` |
| Entropia | ~4.48 bit/byte (payload misto) |
| mtime | stable since inspections L9.5 |

## Metadados FS / SELinux (L9.11)

| Path | mode | uid:gid | SELinux |
|------|------|---------|---------|
| `mcRegistry/Store_1.tf` | 0600 | system:system | `u:object_r:persist_data_file:s0` |
| `backup/00000000.authtokcont` | 0600 | system:system | `u:object_r:mobicore_data_file:s0` |

## Commit during collection

`/dev/block/mmcblk0p22` →`/mnt/vendor/persist` ext4 **`ro,nosuid,nodev,noexec,noatime`** (confirmed before and after the 'cat' for host).
