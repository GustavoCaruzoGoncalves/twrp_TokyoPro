# Level 9.14 — Index (persist RW) — PARTIAL

* *Verdict:** hypothesis of **restor of recovery by confirmed stock**; path LK `fastboot reboot-recovery` validated; RW test **Not yet proof**SWd format because the Trustonic self-initiated in RO**before**the ADB (~4.7s vs ~11s).

**Recovery no device:** L9.12 (via `reboot-recovery`, sem passar pelo Android).  
**Logs:** `logs/level9.14-rw-initialization/`

## Docs

| Doc | Content |
|-----|----------|
| [PERSIST-RW-TEST](LEVEL9.14-PERSIST-RW-TEST.md) | Backup, RW, race, restore stock |
| [TRUSTONIC-RESULTS](LEVEL9.14-TRUSTONIC-RESULTS.md) | Timeline SWd / HALTED |
| [STORE-CHANGES](LEVEL9.14-STORE-CHANGES.md) | Hashes |
| [NEXT-STEPS](LEVEL9.14-NEXT-STEPS.md) | L9.15 required |

## Achados-chave

1. **Stock restores recovery** by booting Android (`init.svc.flash recovery` + empirical pattern).
2. **No** use `fastboot reboot` → Android after flash TWRP.
3. Use **LK** + `fastboot flash recovery` + **`fastboot rebound'** (with hyphen).
4. Auto-start L9.12 monta persist **RO** e tenta format **antes** do race-stop ADB → format falha → HALTED.  
5. Remount RW**after** does not recover processes in D/TEE already stuck.
