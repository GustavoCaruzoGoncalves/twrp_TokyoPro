# Level 9.8 — Root cause (stock vs TWRP)

## Consolidated evidence

1. Trustonic **funciona** no Android 10 stock (daemon + Kinibi KM4).  
2. Persist stock = **RW**; TWRP L9.6 = **RO** (conscious policy).
3. Trustonic binaries TWRP = extract stock (MATCH).
4. Init stock ≠ TWRP: fstab RW, `start` nativo, lista `-r` completa, auth token sob `/data/vendor`.  
5. Falha TWRP: SWd `Mounting partition 1` → MCP 50s → **TEE HALTED**.

## Root Cause (main hypothesis)

** Secure World mount of Secure Storage fails in the TWRP environment** under combination of:

1. **Persist RO** (difference #1 vs stock) — blocks host writings that the stock allows during bootstrap TEE.
2. **Bootstrap/race** — script + sleep vs `start mobicore` nativo + early_hal KM.  
3. **List `-r` incomplete** — missing SWd drivers (secondary; default uuid 0705 is common).

It is not “Trustonic broken in device”: stock proves otherwise.

## What IS NOT

- Obvious binary corruption in the TWRP tree.
- Necessidade de fabricar Store/authtok.  
- RPMB writing test required to explain (not yet measured with post-stock Store hash).
