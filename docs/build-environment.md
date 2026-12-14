# Ambiente de build — auditoria 2026-12-11

## Host

| Item | Valor |
|---|---|
| OS | Windows 10 IoT Enterprise LTSC 10.0.19045 (64-bit) |
| CPU | AMD Ryzen 7 5700X (8C/16T) |
| RAM | ~32 Total GiB (free oscillating; ~2 GiB at measurement — close apps before sync) |
| Disco C: | ~22 GiB free — **insufficient**for Android tree |
| Disco D: | ~335 GiB livres — candidato a workspace |
| Disco F: | ~458 GiB livres — candidato a workspace |
| Disco G: | ~398 GiB livres |

**Decision:** Synchronize and compile in `D:\TWRP-TokyoPro` or `F:\TWRP-TokyoPro`, not in `C:`.

## Ferramentas presentes

| Ferramenta | Version/path |
|---|---|
| Git | 2.55.0.windows.5 |
| Python | 3.13.15 (+ Python 3.11 also installed) |
| Java | Temurin OpenJDK 21.0.13 |
| Clang | LLVM 23.1.6 / 21.1.0 |
| Ninja | 1.13.2 (Chocolatey) |
| ADB/Fastboot | 37.0.3-16887417 (`G:\PS3RecompCodex\android\sdk\platform-tools`) |
| Android SDK | `G:\PS3RecompCodex\android\sdk` (build-tools, ndk, platforms) |
| Chocolatey | 2.7.4 |

## Critical absences

| Item | Status |
|---|---|
| `make` | ausente no Windows |
| `repo` | ausente |
| WSL2 + distro Linux | **Initiated installation; required PC reboot** |
| Docker | ausente |
| magiskboot / unpack_bootimg / avbtool / lpunpack | ausentes |
| mtkclient (pip) | PyPI package not available for Py3.13; install via git after Linux/WSL |

## Conclusion

Build AOSP/TWRP ** is not natively viable on Windows**. Plan:

1. Reiniciar o PC para ativar WSL/VMP.
2. Instalar Ubuntu 22.04/24.04 no WSL2.
3. Install AOSP packages (`git`, `repo`, `curl`, `openjdk-11` or 17 according to branch, `flex`, `bison`, etc.).
4. Workspace em disco D: ou F: montado no WSL (`/mnt/d/...`).
5. Sync `platform_manifest_twrp_aosp` branch `twrp-12.1`.

## Local Scripts Already Created

- `scripts/parse_bootimg.py` — parsing de header v0–v2
