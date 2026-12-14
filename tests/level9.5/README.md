# tests/level9.5 — diagnósticos não destrutivos

| Script | Função |
|--------|--------|
| `collect-runtime.sh` | Snapshot props/ps/nós/dmesg Trustonic |
| `inspect-persist-ro.sh` | Mount RO de `persist`, compara Store, umount |
| `inventory-abi.sh` | NEEDED + hash vs stock (host) |

Variáveis: `SERIAL` (default EYDYTOAQAYLROBWO), `OUT`.

**Proibido:** flash, wipe, dd write, escrita RPMB.
