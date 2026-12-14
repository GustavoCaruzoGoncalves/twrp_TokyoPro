# tests/level9.5 — non-destructive diagnostics

| Script | Role |
|--------|------|
| `collect-runtime.sh` | Snapshot props/ps/nodes/dmesg Trustonic |
| `inspect-persist-ro.sh` | RO mount of `persist`, compare Store, umount |
| `inventory-abi.sh` | NEEDED + hash vs stock (host) |

Variables: `SERIAL` (default EYDYTOAQAYLROBWO), `OUT`.

**Forbidden:** flash, wipe, dd write, RPMB write.
