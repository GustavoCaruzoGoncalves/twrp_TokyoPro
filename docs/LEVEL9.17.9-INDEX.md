# Level 9.17.9 — INDEX

## Objetivo

Corrigir o MTP que exportava nomes FBE cifrados (`D4cVSqic…`) após o unlock CE da 9.17.8, **sem** reconectar USB, sem Disable/Enable MTP que derruba ADB, e sem regressão Trustonic/FBE/GUI.

## Baseline

| Item | Valor |
|------|-------|
| Instalada (até flash autorizado) | **9.17.8-exp** `23f59498…` |
| Segura | **9.17.6-exp** `25a78185…` |
| Proibida | **9.17.7-exp** `f74de7df…` (brick enforcing) |
| Esta build | **9.17.9-exp** (experimental; **não flashada** nesta tarefa) |

## Documentos

| Doc | Tema |
|------|------|
| [MTP-ROOT-CAUSE](LEVEL9.17.9-MTP-ROOT-CAUSE.md) | Causa raiz e evidência 9.17.8 |
| [MTP-REFRESH](LEVEL9.17.9-MTP-REFRESH.md) | Alternativa A: Remove+Add |
| [FBE-INTEGRATION](LEVEL9.17.9-FBE-INTEGRATION.md) | Hooks pós `tokyopro.fbe.ce/sdcard` |
| [USB-REGRESSION](LEVEL9.17.9-USB-REGRESSION.md) | Por que não Disable_MTP |
| [HARDWARE-VALIDATION](LEVEL9.17.9-HARDWARE-VALIDATION.md) | Matriz (host NOT TESTED até flash) |

## Restrições

Sem flash · sem wipe · sem RPMB · 9.17.6/7/8 preservadas · SELinux permissive recovery.

## Changelog (resumo)

- `Refresh_MTP_Storage_After_FBE()` em `partitionmanager.cpp`
- Hooks em `twrp.cpp` após HIDL unlock e após `Enable_MTP` (pending)
- ADD idempotente em `mtp_MtpServer.cpp` (replace same storage ID)
- `TW_DEVICE_VERSION := TokyoPro-level9.17.9-exp`
