# Required checklist before any permanent flash

## 1. Target partition (confirmed in LK of this device)

| Item | Valor |
|---|---|
| Nome | ‘recovery’ — do not use without reason |
| Tamanho | `0x2000000` = **33554432 bytes** |
| A/B | no (`slot-count: 0`) |
| Visible in | **LK fastboot** (`is-userspace: no`) |
| Fastbootd visible | ** No |

## 2. Verifiable backup (CONCLUDED 2026-12-11)

Pastas:

- `artifacts/device_dump_20261211-124527/`
- espelho: `D:\TWRP-TokyoPro\backups\TokyoPro_20261211-124527\`

| Partition | Bytes | SHA-256 |
|---|---:|---|
| recovery | 33554432 | b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6 |
| recovery2 | 33554432 | b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6 (=recovery) |
| boot | 33554432 | 17c6b93f17d50fb6a291c743e3c3af5219b9a265799b1d2a0588eec08b4dc01b |
| boot2 | 33554432 | 4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8 |
| vbmeta | 8388608 | d9de4f04bd265cc18e70e39bdbfe07ae05b50ce90d8c2e5f531f23a2fb5652e8 |
| vbmeta_system | 8388608 | 6810ae8aa63cafe3199a0eeb86e94e4a6d9940048e405fff2ca007b2071bd80a |
| vbmeta_vendor | 8388608 | 0d51f563ef132e04bcdb4f6d5ae08edf59532d6aef82804012f29f7071cbcd10 |
| dtbo | 8388608 | ce6740d3b08f9598710c82345808dd57229cc5f5f9d4bcc91cd22cdee39a5810 |

Method: WSL + usbipd + mtkclient BROM/kamakiri, **read only**. See `METHOD.txt' in dump and `docs/permanent-install-authorization.md`.

## 3. Restore method (with physical backup)

| Scene | Method |
|---|---|
| Recovery ruim mas LK OK | `fastboot flash recovery artifacts/device_dump_20261211-124527/recovery.img` |
| Fastboot inaccessible | mtkclient `w recovery` with dump above (pipeline WSL/usbipd proven in reading; untested writing) |
| Soft-brick leve | Mobile Upgrade S / Gotu2 Alcatel (oficial) — a validar download |
| Dump GitHub eng | ** Use |

‘recovery2’ on-device remains stock if **not** is flashed — additional mitigation.

## 4. Comparison original image × candidate

Antes do flash:

- [ ] SHA stock `recovery` ≠ candidata (esperado)
- [ ] header version, page size, compatible base/offsets
- [ ] tamanho candidata ≤ `partition-size:recovery`
- [ ] cmdline contains `bootopt=64S3.32N2.64N2`
- [ ] DTB referencia MT6765
- [ ] Decide AVB policy (`--disable-verity/--disable-verification` in vbmeta ** only with backup)

## 5. Hardware correto

Candidate must declare / contain:

- platform `mt6765` / board `MT6765` / device `k62v1_64_bsp` ou `TokyoPro`
- 4.9 family prebuild MTK kernel 5029
- recovery size 32 MiB

## 6. Riscos AVB

- Apparatus: `unlocked: yes`, LK `secure: no`, but old system props showed verity hanging.
- Flash de recovery custom **pode** ser revertido pelo stock ou falhar verify.
- IvanIsOK documents possible vbmeta need with disabled verification.
- Risk: recovery brik; mitigation = backup + LK fastboot or mtkclient restore.

## 7. Decision go/no-go

Permanent flash**only if:

1. SHA-256 backup of the physical device exists and is archived.
2. Restore method tested ** at least** until the point of having files and commands ready (without running them for nothing).
3. Temporary alternatives (`fastboot boot` / rebuild without AVB-as-boot) already evaluated.
4. User aware that Vol+ after 'fastboot reboot' is the flow XDA — and that 'fastboot rebound' is risky.
