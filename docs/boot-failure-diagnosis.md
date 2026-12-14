# Diagnosis: ‘fastboot boot’ → Return to bootloader

## What **not** is evidence of TWRP initiated

| Evento | Significado real |
|---|---|
| 'Sending 'boot.img' OKAY' | USB transferred 32 MiB to LK |
| `Booting OKAY` | LK **accepted the boot** command and started the handoff |
| Fastboot device missing ~45 s | He could be trying to boot, panic, or fallback. |
| Returns to fastboot without ADB `EYDY...` | **Recovery did not remain**; failure at some post-handoff stage |

No log of `adbd`, `ro.twrp.version` or IU was obtained. So there was Level 5.

## Possible failure stages

```
[1] USB download          → OK (comprovado)
[2] LK parse header v2    → provavelmente OK (offsets iguais ao stock boot)
[3] AVB verify temp boot  → SUSPEITO
[4] Load kernel+dtb+dtbo → possible (dtb addr 
[5] Kernel early init → possible panic (without UART)
[6] Recovery userspace → without evidence (without ADB)
[7] Fallback to LK        → observado (~45s)
```

## Hypotheses sorted by evidence

### H1 — 'fastboot boot' treats the image as **boot**, but AVB marks **recovery** (strong)

- IvanIsOK Footer/vbmeta declares partition/`hashtree` **`recovery`**.
- The 'fastboot boot' protocol announces 'Sending 'boot.img'.
- In many MediaTek LKs, temporary boot checks the blob as boot; name/AVB mismatch → silent rejection and return to fastboot.
- **It does not prove kernel panic**; it may not even run the kernel.

### H2 — fastboot boot is incomplete in this LK (strong / common in MTK)

- XDA guide of the same door recommendations **flash in `recovery` ** + Vol+, and only “if possible” test fastboot boot.
- Our test is consistent with “accepted command, runtime does not sustain”.
- `secure: no` and `unlocked: yes` do not guarantee full support for temporary boot.

### H3 — DTB/DTBO/kernel differ from the hardware of this unit (average)

- Kernel e DTB da IvanIsOK **≠** dump eng `k62v1` do GitHub.
- `dtb addr` recovery `0x41f78000` vs stock boot dump `0x47880000`.
- Yet the IvanIsOK port reports boot ** after flash** at 5029Y – suggests that the problem of our test is more H1/H2 than fatal DTB, **if** hardware is equivalent.

### H4 — Kernel panic without USB console (low average until there is UART/pstore)

- No `last kmsg`/`console-ramoops` accessible by the current LK.
- OEM Commands Useful for Log Dump ** are exposed (`oem device-info` etc. failed).

## LK evidence collected (non-destructive)

Ver `logs/lk-oem-probe.txt` e `logs/fastboot-lk-getvar-all.txt`.

- Bootloader version string contains `k62v1 64 bsp` + timestamps 2021/2022.
- `oem lks = 0`.
- Without `fetch` → impossible to pull `recovery`/`boot` stock via fastboot.

## Next diagnostics without flash

1. **Dump read-only via mtkclient**(`r boot,recovery,vbmeta,vbmeta system,vbmeta vendor`) with BROM/preloader apparatus — **without**`w`/`e`/`da seccfg`.
2. Compare SHA from the ‘recovery’ device stock with IvanIsOK.
3. Inspect pstore after further attempt (if dump reveals readable partition `expdb`/ramoops).
4. Repeat 'fastboot boot' with image **Reconstructed without AVB footer** / signified as 'boot' (diagnosis experiment, still time) — only after sync/build itself.
5. User visual observation (logo / black / vibration) in 45 s.

## WHAT NOT TO DO YET

- Permanent flash without SHA-256 backup of ‘recovery’ This device.
- Assuming that Vol+ + flash is the only way before you understand H1/H2.
- Usar mtkclient para unlock/erase/write.
