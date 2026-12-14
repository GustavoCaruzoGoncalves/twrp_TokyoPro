# Level 9.12 — Analysis SPS4

## Evidence available

| Source | Result |
|-------|-----------|
| Host file post-stock | Magic ASCII **`SFS4`** nos primeiros 4 bytes |
| `mcDriverDaemon` strings | `Store_%1X.tf`, `--Px PARTITION`, **sem** string `SFS4` |
| `libMcClient.so` | sem `SFS4` |
| Headers/docs no workspace | ** None* documented SPS4 layout |

## Interpretation (levels)

1. **Strings/host:** safe partition file in path `--P1` looks container **SFS** (Secure File System) version **4** in magic.
2. **Static NWd:**Deep formatting/validation probably in **Secure World**, not in the userspace daemon.
3. * * Unproven: ** Size offsets, checksums, records, EOF markers.

## Policy L9.12

Parser in diagnostic mode**:

- reconhece magic `SFS4`;
- aplica limites de tamanho **observados** (min 4096, max 65536, align 512);
- ** declares valid structure / secure storage valid;
- `store_struct=diag_sfs4_magic`.

Magic alone ** does not authorize writing or TEE clans.
