# Level 9.17 — Próximos passos

## Estado

Com **9.17.2** (`MC_AUTH` + `user system` + tmpfs `/data/vendor/mcRegistry`, `DATA_MCR=1`):

- TEE/KM/RPMB continuam PASS por boot
- Partition 1 **ainda** `failed to mount` → `corrupted` → `formatted` em **todo** boot
- TWRP formata inclusive Store deixado pelo Android stock

## Automação (não pedir manual)

`scripts/tokyopro-device.sh`:

- `tp_wait_lk` — escapa fastbootd, settle LK
- `tp_flash_and_recovery` — flash + `reboot-recovery`
- `tp_bounce_stock_then_twrp` — Android → **reflash TWRP** (stock restaura recovery)

Sempre: settle ≥12s no LK; nunca flash recovery no fastbootd.

## L9.17.3 / L9.18 candidatos

1. `logwrapper` no `mobicore` → provar `Found AuthToken` / `Failed to pass Auth Token to Kinibi`
2. Comparar ioctl RPMB / `androidboot.rpmb_status` stock vs recovery
3. Avaliar se STH2 exige drivers `-r` extras **só após** mount (sem esgotar sessões no boot)
4. CE decrypt (credencial) — separado da persistência STH2

## Não fazer às cegas

- Não voltar lista `-r` completa sem plano anti-res4
- Não restaurar backups Store
- Não declarar PASS só porque TEE sobe após format
