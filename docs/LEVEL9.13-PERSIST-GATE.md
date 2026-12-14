# Level 9.13 — Persist gate em hardware

## Mount

```
/dev/block/mmcblk0p22 /mnt/vendor/persist ext4 ro,nosuid,nodev,noexec,noatime
```

Físico · ext4 · **RO** · sem tmpfs.

## Props do gate L9.12

| Prop | Valor |
|------|-------|
| `tokyopro.persist.available` | **1** |
| `tokyopro.persist.ready` | **1** |
| `tokyopro.persist.store_magic` | **SFS4** |
| `tokyopro.persist.store_struct` | **diag_sfs4_magic** |
| `tokyopro.persist.store_bytes` | **4096** |
| `tokyopro.persist.auth_bytes` | **152** |
| `tokyopro.persist.source` | `/dev/block/mmcblk0p22` |
| `tokyopro.persist.opts` | `ro,ext4` |
| store SHA | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| auth SHA | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

## Conclusões gate

- Bloqueio por **18432 eliminado** — ready=1 com 4096.  
- SFS4 reconhecido em modo **diagnóstico** (não “secure storage validado”).  
- `tee.swd`/`tee.km` permaneceram **0** (correto).  
- Persist **continuou RO**; Store hash **inalterado** após tentativa SWd de format.
