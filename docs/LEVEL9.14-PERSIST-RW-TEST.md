# Level 9.14 — Persist RW + restore da recovery

## Hipótese do utilizador (confirmada)

> Toda vez que vai pro stock, restaura o recovery original.

| Evidência | Detalhe |
|-----------|---------|
| Empírica | Flash L9.12 → `fastboot reboot` → Android → `adb reboot recovery` → **recovery stock** |
| Stock | `init.svc.flash_recovery` presente (L9.8 inventory) — serviço AOSP `install-recovery` / applypatch |
| `recovery2` | Existe (`mmcblk0p5`); **não** gravada (sem auth) |

**Regra operacional:** após flash TWRP, **nunca** bootar Android antes de entrar na recovery.

## Método que funciona (LK)

```
fastboot reboot bootloader          # se estiver em fastbootd
fastboot flash recovery L9.12.img   # só recovery
fastboot reboot-recovery            # COM HÍFEN — OKAY neste LK
# NÃO: fastboot reboot recovery (espaço) — unknown command
# NÃO: fastboot reboot → Android
```

## Backup pré-RW (host, preservado)

`logs/level9.14-rw-initialization/evidence-pre-rw/`

| Arquivo | SHA-256 |
|---------|---------|
| Store (pré) | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| authtok | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

## Sessão TWRP válida (`reboot-recovery`)

- `ro.twrp.tokyopro.level=9.12-exp`, uptime ~12–16s  
- Race-stop + remount RW `mmcblk0p22` → **MOUNT_RW_PHYSICAL_OK**  
- Porém SWd já tinha corrido em RO aos ~5.7s (ADB só ~11s)

## Limitação do race

| t | Evento |
|--:|--------|
| ~2.5s | persist mount RO + ready=1 |
| ~4.7s | admin_open / Trustonic |
| ~5.7s | Mounting → corrupted → **Formatting → failed** (ainda RO) |
| ~11s | ADB disponível — tarde demais |
| ~15s | remount RW + restart — TEE já preso / D-state |

Sem alteração de código, **não** é possível remount RW antes do primeiro format.
