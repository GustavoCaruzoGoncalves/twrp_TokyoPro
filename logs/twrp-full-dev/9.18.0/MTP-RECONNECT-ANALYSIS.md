# MTP-RECONNECT-ANALYSIS — 9.18.0

## Preserved (9.17.13)

- `MtpDevHandle::start` **reutiliza** fd se ≥0 (sem 2.º `open` → sem EBUSY).  
- `run()` faz `close()` ao sair → liberta `open_excl`.  
- Path real: `/dev/mtp_usb` (sem FFS mtp).

## Problema observado em 9.17.13 HW

After the session (e.g. unmount gvfs), `run()` returned and `wait mtp transport ready` via **0 ms** (UDC+mtp usb still “ready”) → thousands of reopen.

## Correction 9.18.0

`wait_mtp_reconnect_settle()`:

1. Cooldown 800 ms  
2. Wait till 3 s for edge**not-ready**
3. Depois espera ready (timeout 5 s)  
4. Only then new `run()` / open

No arbitrary sleep as single synchronization; explicit state ready/not-ready + minimum cooldown.

## Riscos residuais

- Cable always connected without unbind UDC: cooldown still avoids spin at 0 ms; reopen periodic possible until IO stabilizes — better than 1238 loops/s.
- HW validation: **NOT VALIDATED** at this stage (HOST only).
