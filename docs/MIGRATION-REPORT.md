# Relatório de migração — Windows/WSL2 → Linux Mint

**Data:** 2026-12-11  
**Objetivo:** Mint nativo (ext4) como ambiente principal. Sem flash, sem apagar origem.

## Fontes

| Origem Windows/WSL | Montagem Mint | Destino nativo |
|---|---|---|
| `C:\Users\...\Documents\twrp_TokyoPro` | `/media/gustavo/WindowsC/.../twrp_TokyoPro` | `~/android/twrp_TokyoPro` |
| `D:\TWRP-TokyoPro\firmware_stock\5029Y-...` | `/media/gustavo/SSD NVME/TWRP-TokyoPro/firmware_stock/...` | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| `D:\TWRP-TokyoPro\backups\` | `.../backups/` | `~/android/device_dumps` |
| `\\wsl$\Ubuntu\home\twrp\android` | VHDX em `AppData/Local/wsl/.../ext4.vhdx` (50 GiB) | Sync fresco em `~/android/twrp-src` (+ cópia VHDX se necessário) |

## O que foi migrado

| Item | Status |
|------|--------|
| Repositório Git completo (`.git`, branches, working tree) | Copiado via `rsync -aH` |
| Branch `develop/twrp-bringup` @ `ff6a904` | Preservada |
| Alterações não commitadas (~120 entradas dirty) | Preservadas — **sem** reset/clean/checkout destrutivo |
| Builds Level 5–8 | Em `builds/` / `builds/experimental/` |
| Docs, scripts, artifacts, recovery tree | Preservados |
| Firmware FOTA 31 arquivos / ~5,01 GiB | Copiado e validado |
| Backup `TokyoPro_20261211-124527` | Copiado e validado |
| Ambiente Windows/WSL/NTFS | **Intacto** (não apagado) |

## Git (pós-migração)

```
HEAD: ff6a90404a29779c65af715e4885f84f73d21101
branch: develop/twrp-bringup
branches: develop/twrp-bringup, main, origin/main
tags: (nenhuma)
dirty: sim (modificados + untracked: docs, builds, scripts, Trustonic Level 8, …)
```

Nenhum commit ou push foi feito nesta migração.

## Firmware

- Path Mint: `~/firmware/5029Y-GB7TBRF2_4FBPTYP0`
- Manifesto independente: `~/android/logs/firmware-SHA256SUMS-mint-20261211.txt`
- Comparação com `SHA256SUMS.txt` (UTF-16): **18/19 OK**; único mismatch: `manifest.json` (metadado JSON, não imagem)
- Cross-check docs: boot/recovery/vendor/system/product/oem **OK**
- Level 8 img: SHA `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` **OK**

## Árvore Android TWRP

- Árvore parcial em `D:\...\android` (~1,5 GiB) **não** usada como base de build.
- Política: `repo sync` limpo em `~/android/twrp-src` (ext4).
- VHDX WSL: cópia/reparo em workspace Mint quando necessário; original não alterado preferencialmente.

## Scripts adaptados

- `twrp-build.sh` → paths Mint (`~/android/twrp-src`, saída `builds/mint-repro/`)
- `scripts/build-recovery-mint.sh` → build nativo sem sobrescrever L5–L8
- `scripts/setup-mint-build-env.sh` → bootstrap apt + env
- `scripts/validate-firmware-mint.sh` → integridade SHA-256
- `~/android/env-tokyopro.sh` → variáveis de ambiente

## Pendências de migração

1. Reabrir o Cursor em `~/android/twrp_TokyoPro` (workspace canônico ext4).
2. Concluir `repo sync` + rebuild Level 8 em `builds/mint-repro/`.
3. Extrair do VHDX WSL apenas artefatos úteis (`out/`, logs) se ainda não cobertos pelo sync.
4. Manter NTFS como cold storage até validação completa do rebuild.

## Critério de sucesso (estado)

| Critério | Estado |
|----------|--------|
| Workspace em ext4 | Sim |
| Git + dirty preservados | Sim |
| Firmware completo + hashes | Sim |
| Dependências host | Sim |
| Rebuild TWRP no Mint | **OK** — `builds/mint-repro/…level8-mint-repro.img` (12:43, 32 MiB) |
| Flash | **Não executado** (correto) |

## Rebuild Mint vs Level 8

| | Level 8 original | Mint repro |
|--|--|--|
| Tamanho | 33554432 | 33554432 |
| SHA-256 | `56f58bc9…34af` | `e8e03f06…19d6` |
| bootimg/cmdline | idênticos em `file(1)` | idem |
| Flash | não | não |

Hash diferente é esperado (sync limpo + host diferente + sem ccache). Original preservado.
