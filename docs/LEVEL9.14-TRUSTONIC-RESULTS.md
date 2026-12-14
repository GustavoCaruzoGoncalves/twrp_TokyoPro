# Level 9.14 — Trustonic Results

## Timeline (fresh TWRP boot via 'reboot-recovery`)

| t (s) | Evento |
|------:|--------|
| 4.74 | `admin_open` |
| 5.71 | `Mounting partition 1` → **failed to mount** |
| 5.71 | MCP res 32; rpmb open fail |
| 5.72 | `Partition 1 is corrupted` → **Formatting** → **failed to format** |
| 6.72 | `admin_release` |
| 9.74 | novo `admin_open` / Mounting hang |
| 19–50 | MCP wait 10s…50s |
| 60.0 | **TEE HALTED** |

Persist was already **RW** when we observed HLTED, but the format failed at 5.7s under RO**. Remount later RW did not undo the HALT.

## Success criteria

| Criteria | Result |
|----------|-----------|
| Persist RW confirmada | ** Yes** (after race) |
| Partition 1 init OK | ** No** (format failed RO) |
| Sem TEE HALTED | ** No** |
| Stable Daemon | ** No** (D `mcp open session`) |
| SWd operacional | ** No** |
| Kinibi KM4 | ** No** |
| RPMB manual | nenhuma |

## Conclusion

RW alone** after** the auto-start is not enough. It is necessary to start Trustonic already with persist RW** (or without auto-start until authorization) — candidate L9.15.
