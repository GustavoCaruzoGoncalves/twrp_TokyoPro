# Level 9.17 — Next steps

## Estado

Com **9.17.2** (`MC_AUTH` + `user system` + tmpfs `/data/vendor/mcRegistry`, `DATA_MCR=1`):

- TEE/KM/RPMB continue PASS per boot
- Partition 1 ** 'failed to mount' → 'corrupted' → 'formatted' in ** all** boot
- TWRP formata inclusive Store deixado pelo Android stock

## Automation (do not ask manual)

`scripts/tokyopro-device.sh`:

- `tp_wait_lk` — escapa fastbootd, settle LK
- `tp_flash_and_recovery` — flash + `reboot-recovery`
- `tp_bounce_stock_then_twrp` — Android → **reflash TWRP** (stock restaura recovery)

Sempre: settle ≥12s no LK; nunca flash recovery no fastbootd.

## L9.17.3 / L9.18 candidatos

1. `logwrapper` no `mobicore` → provar `Found AuthToken` / `Failed to pass Auth Token to Kinibi`
2. Comparar ioctl RPMB / `androidboot.rpmb_status` stock vs recovery
3. Evaluate whenher STH2 extra requirements '-r' drivers **only after**mount (no sessions run out on boot)
4. EC decrypt (credential) — separate from persistence STH2

## Do not do it blind

- Do not return complete list `-r` without anti-res4 plan
- Do not restore Store backups
- Do not declare PASS just because TEE goes up after format
