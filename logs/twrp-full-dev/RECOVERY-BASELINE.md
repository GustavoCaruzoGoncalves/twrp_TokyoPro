# RECOVERY-BASELINE — TokyoPro (congelado)

## Aparelho (estado esperado / confirmado 2026-12-14)

| Campo | Valor |
|-------|-------|
| Modelo | TECTOY_5029Y |
| Device | TokyoPro |
| SoC | MT6765 |
| Firmware | v4FBP-0 |
| Android | 10 (API 29) |
| Recovery instalada | **stock** |
| Recovery SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Partição recovery | `mmcblk0p4` / 33554432 bytes |
| Magisk | 28.1 |
| Módulo | `tokyopro_tee_fix` |
| TEE | HALTED = 0; Mobicore / KM Trustonic / Gatekeeper OK |
| PIN | `POST-9.18.1-ROLLBACK-PIN: PASS` |
| Crypto userdata (baseline) | Fisicamente montável sem FBE activo; props podem contradizer |

## Procedimento de flash TWRP validado

1. ADB no Android (root/su)  
2. Push imagem 32 MiB  
3. `dd` → `/dev/block/by-name/recovery` apenas  
4. Readback + SHA-256  
5. `adb reboot recovery`  
6. **Rollback obrigatório** para stock no fim da sessão  

`fastboot boot`: **NOT SUPPORTED** neste fluxo.

## Baseline TWRP de referência (última HW completa)

- **9.17.13** — MTP-FULL-PASS + rollback PIN  
- **9.18.1** — backup boot + sideload TEST-ONLY + MTP + rollback PIN  

Ambas as imagens permanecem no inventário; aparelho fica em **stock**.
