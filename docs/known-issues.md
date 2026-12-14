# Problemas conhecidos

## Session 2026-12-11

### Offline device after fastboot rebound

During the audit, a diagnostic script mistakenly executed:

```text
fastboot reboot recovery
```

O comando foi aceito (`OKAY`). Em seguida o TokyoPro (`EYDYTOAQAYLROBWO`) deixou de aparecer em `adb` e `fastboot`.

IvanIsOK port XDA guide explicitly alerts to **not** use `fastboot rebound recovery` if recovery can fail; recommends `fastboot rebound` + Vol+.

**Suggested recovery (handbook):**

1. Hold Power ~15–20 s to force shutdown/reboot.
2. Entrar em fastboot do bootloader: Power + Vol−.
3. Alternativa: Power + Vol+ (recovery/stock).
4. If only BROM/preloader: use mtkclient only for **reading** until there is backup.

### C: no space for sync AOSP

~22 GiB livres. Usar D: ou F:.

### WSL requer reboot

WSL/VMP components installed; host reboot required before sync/build.

### Device tree legado (Omni 9) obsoleto

Incompatible with header v2 / vendor Q / evidence of real hardware.

### 'fastboot match' unavailable

Unable to pull 'boot.img' straight from the current fastbootd.
