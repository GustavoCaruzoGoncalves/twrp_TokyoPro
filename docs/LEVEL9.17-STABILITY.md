# Level 9.17 — Stability

## Reboot path

Sempre LK: `adb reboot bootloader` → settle ≥12s → `fastboot reboot-recovery`  
(`adb reboot recovery` pendura.)

## 9.17.2 (tmpfs mcRegistry) — 2 ciclos

| Boot | DATA_MCR | Format | Store |
|------|----------|--------|-------|
| 1 | 1 | **SIM** | 18432 `d82b0045…` |
| 2 | 1 | **SIM** | 4096 `fbfe9dd0…` |

TEE props: daemon/swd/km=1; `mc_ret=0`; res4 não observado nestes boots.

**Persistência STH2: FAIL**
