# Ambiente de build — auditoria 2026-12-11

## Host

| Item | Valor |
|---|---|
| OS | Windows 10 IoT Enterprise LTSC 10.0.19045 (64-bit) |
| CPU | AMD Ryzen 7 5700X (8C/16T) |
| RAM | ~32 GiB total (livre oscilando; ~2 GiB no momento da medição — fechar apps antes do sync) |
| Disco C: | ~22 GiB livres — **insuficiente** para árvore Android |
| Disco D: | ~335 GiB livres — candidato a workspace |
| Disco F: | ~458 GiB livres — candidato a workspace |
| Disco G: | ~398 GiB livres |

**Decisão:** sincronizar e compilar em `D:\TWRP-TokyoPro` ou `F:\TWRP-TokyoPro`, não em `C:`.

## Ferramentas presentes

| Ferramenta | Versão / caminho |
|---|---|
| Git | 2.55.0.windows.5 |
| Python | 3.13.15 (+ Python 3.11 também instalado) |
| Java | Temurin OpenJDK 21.0.13 |
| Clang | LLVM 23.1.6 / 21.1.0 |
| Ninja | 1.13.2 (Chocolatey) |
| ADB/Fastboot | 37.0.3-16887417 (`G:\PS3RecompCodex\android\sdk\platform-tools`) |
| Android SDK | `G:\PS3RecompCodex\android\sdk` (build-tools, ndk, platforms) |
| Chocolatey | 2.7.4 |

## Ausências críticas

| Item | Status |
|---|---|
| `make` | ausente no Windows |
| `repo` | ausente |
| WSL2 + distro Linux | **instalação iniciada; reboot do PC necessário** |
| Docker | ausente |
| magiskboot / unpack_bootimg / avbtool / lpunpack | ausentes |
| mtkclient (pip) | pacote PyPI não disponível para Py3.13; instalar via git após Linux/WSL |

## Conclusão

Compilação AOSP/TWRP **não é viável nativamente no Windows**. Plano:

1. Reiniciar o PC para ativar WSL/VMP.
2. Instalar Ubuntu 22.04/24.04 no WSL2.
3. Instalar pacotes AOSP (`git`, `repo`, `curl`, `openjdk-11` ou 17 conforme branch, `flex`, `bison`, etc.).
4. Workspace em disco D: ou F: montado no WSL (`/mnt/d/...`).
5. Sync `platform_manifest_twrp_aosp` branch `twrp-12.1`.

## Scripts locais já criados

- `scripts/parse_bootimg.py` — parsing de header v0–v2
