# Point of authorisation — permanent installation (NO EXECUTED)

**Status:** validated physical backup · technically approved candidate image · **waiting explicit user confirmation before any `flash`.**

## 1. Backup of the original recovery (completed)

| Campo | Valor |
|---|---|
| Origin | ‘recovery’ physical partition of the device ‘EYDYTOAQAYLROBWO’ (TECTOY ON / TokyoPro) |
| Method | * *Only read** mtkclient via WSL2 + usbipd (BROM USB `0e8d:0003`) + kamakiri MT6765 |
| File | `artifacts/device_dump_20261211-124527/recovery.img` |
| Independent copy | `D:\TWRP-TokyoPro\backups\TokyoPro_20261211-124527\recovery.img` |
| Tamanho | **33554432** bytes (`0x2000000`) |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Partition Validation | Size = LK partition-size:recovery; head boot v2; cmdline `JRD VERSION MARK R4FBP0P0CX00`; DTB MT6765 |
| `recovery2` | **Even SHA-256** (identical mirror on-device) |

In addition to dumps (same session, same folders): `boot`, `boot2`, `vbmeta`, `vbmeta system`, `vbmeta vendor`, `dtbo` — see `manifest.json` / `SHA256SUMS. txt`.

## 2. Recovery — what is (and is not) guarantee

### Caminho real de restore (preferencial)

With **LK fastboot** accessible (`is-userspace: no`):

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery artifacts/device_dump_20261211-124527/recovery.img
```

Optional (only if `recovery2` is also changed):

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery2 artifacts/device_dump_20261211-124527/recovery2.img
```

### Caminho emergencial

- mtkclient **write** via the same pipeline WSL/usbipd/kamakiri (proven for **reading**; writing **not tested** at this stage).
- Official Alcatel/TCL (Mobile Upgrade) tool — not validated here.

### Limitations (non-negotiable)

- Backup **not** includes `preloader`, `lk`, `lk2`, `tee*`, `nvram`, `seccfg`, GPT complete.
- If the LK fails to enumerate and the BROM/kamakiri fails, this set **not** is total brik-recovery.
- Dump GitHub ng **not** replaces these files.
- Having ‘recovery2’ identical to the stock ** on the appliance** is extra mitigation ** Only until we flash `recovery2`**.

## 3. Validation of the candidate image

File: `builds/twrp-TokyoPro-20261211-122451-unofficial. img`
SHA-256 confirmed: `358e80f1bbf8a214d f0f78c68c6890188266e666827e074122dd799cdd3d2f18`  
Size: **33554432** (= 'recovery' partition).

| Item | Physical Stock | Nossa imagem | IvanIsOK | Veredito |
|---|---|---|---|---|
| Header | v2 | v2 | v2 | OK |
| page_size | 2048 | 2048 | 2048 | OK |
| kernel_addr | 0x40080000 | 0x40080000 | 0x40080000 | OK |
| ramdisk_addr | 0x51b00000 | 0x51b00000 | 0x51b00000 | OK |
| tags_addr | 0x47880000 | 0x47880000 | 0x47880000 | OK |
| cmdline bootopt | 64S3,32N2,64N2 | igual | igual | OK |
| JRD mark | R4FBP0P0CX00 | R4FAY0Y0CX00 | R4FAY0Y0CX00 | acceptable (door 5029Y) |
| Kernel SHA | 32a8e905… (stock) | e0d40b7c… (=Ivan) | e0d40b7c… | TWRP port, not stock |
| DTB SHA | a7fc23fd… | a7fc23fd… | a7fc23fd… | **Identical to stock** |
| DTBO SHA | a654adf7… | a654adf7… | a654adf7… | **Identical to stock** |
| Ramdisk | ~6.8 MiB stock | ~18.6 MiB TWRP | ~18.3 MiB TWRP | esperado |
| AVB footer | sim (avbtool 1.1.0) | sim (1.2.0) | sim (1.2.0) | presente |
| Fits on partition | 32 MiB | 32 MiB | 32 MiB | OK |

fastboot boot failed in runtime for IvanIsOK and for our (H1/H2). This ** does not** invalidates flash in `recovery` + Vol+.

## 4. Installation procedure (MediaTek / this unit)

### Correct partition

- **Alvo:** `recovery` (LK), tamanho `0x2000000`.
- **No** use `boot` / `boot2' for permanent TWRP in this layout.
- **'recovery2`:** stock mirror; **Don't flash** on the first attempt (keeps stock copy on eMMC).
- Visible in LK (`is-userspace: no`); **not** in fastbootd.

### AVB

- Apparatus: `unlocked: yes`, `secure: no`.
- SBC/SLA/DAA ativos no BROM (por isso o dump precisou de kamakiri).
- Flash recovery custom **may** require vbmeta with verification disabled in some units; backups of `vbmeta*` are ready.
- **First try:** just `recovery', without playing vbmeta.

### Boot in physical recovery

1. After flash: 'fastboot reboot' (or Power off).
2. Entrar com **Vol+ + Power** (procedimento documentado XDA / `docs/recovery-procedure.md`).
3. **No** use 'fastboot rebound' if the image fails (hard loop risk).

### Alinhamento XDA / 5029Y

- Porta IvanIsOK (Alcatel 3L 2020 / 5029Y / TokyoPro) recomenda flash em `recovery` + Vol+.
- This unit: same codename LK `k62v1 64 bsp`, serial TECTOY, mark `R4FBP0P0CX00` — correct family; not generic “any MT6765”.

## 5. Exact installation control (DO NOT EXECUT UNTIL AUTHORIZATION)

Prerequisites at flash time:

- Apparatus in **LK fastboot**(`fastboot getvar is-userspace` →`no`)
- Serial `EYDYTOAQAYLROBWO`
- Backup e mirror intactos (SHA acima)

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery C:\Users\Administrator\Documents\twrp_TokyoPro\builds\twrp-TokyoPro-20261211-122451-unofficial.img
```

Depois (entrada manual):

```text
fastboot -s EYDYTOAQAYLROBWO reboot
```

Immediately hold **Vol+** (with Power as needed) until recovery.

### Emergency return (if TWRP does not start)

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery C:\Users\Administrator\Documents\twrp_TokyoPro\artifacts\device_dump_20261211-124527\recovery.img
fastboot -s EYDYTOAQAYLROBWO reboot
```

---

**Waiting for explicit user authorization to run 'flash'.**
