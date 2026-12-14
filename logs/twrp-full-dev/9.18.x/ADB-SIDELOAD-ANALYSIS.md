# ADB-SIDELOAD-ANALYSIS — 9.18.x

## Code

- `twrpinstall/adb_install.cpp` → `twrp_sideload`
- USB config `sideload`; FUSE sideload host path
- After receiving call `TWinstall zip`
- MTP interaction: sideload changes USB config — risk of conflict with MTP (already stabilized on 9.17.13.9.18.0 reconnect)

## Fluxo auditado (HOST)

1. Reception → staging
2. SHA-256  
3. Validation ZIP structure
4. Hand-off conceptual ao installer  
5. ** Without** written in `/dev/block/*`

## Estado

| Item | Classification |
|---|---|
| TWRP base implementation | Presente |
| Testes offline | PASS (simulador) |
| Device test | **NOT TESTED** / prohibited at this stage |
