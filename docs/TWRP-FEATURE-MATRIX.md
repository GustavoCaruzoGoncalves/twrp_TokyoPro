# Matriz de funcionalidades TWRP — TokyoPro

**Atualizado:** 2026-12-11  
**Recovery sob teste de referência:** Level 9-prep instalado (`3.7.1_12-TokyoPro-level9-prep`) — smoke 2026-12-11  
**Stock de referência:** Android 10 `v4FBP-0` (restaurado)  

Estados permitidos:
- **Confirmado** — validado no hardware real
- **Parcialmente funcional** — funciona com limitações conhecidas
- **Não testado** — implementado ou preparado, sem prova no device
- **Não funcional** — tentado e falhou
- **Não suportado** — fora do escopo / incompatível com o HW/firmware

> Implementação ≠ validação. Itens só no código permanecem **Não testado**.

## Interface e hardware

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| Inicialização recovery | Confirmado | L5/L6/L9-prep: Vol+ / `reboot recovery` → UI |
| Resolução 720×1520 | Confirmado | fbdev/DRM L5/L6; stock wm size idem |
| Touchscreen | Confirmado | `fts_ts` + `mtk-tpd`; UI navegável |
| Brilho | Confirmado | `TW_BRIGHTNESS_PATH` lcd-backlight; ajuste runtime L6 |
| Rotação | Não suportado | Tema portrait; não priorizado |
| Temperatura CPU | Parcialmente funcional | Path thermal_zone1 configurado; UI pouco exercitada |
| Bateria | Parcialmente funcional | sysfs capacity em recovery; dumpsys ausente no TWRP |
| Reboot system | Confirmado | Pós-restore; cuidado com BCB |
| Reboot bootloader | Confirmado | Histórico LK fastboot |
| Reboot recovery | Confirmado | Vol+ / reboot recovery |
| Power off | Não testado | Comando disponível; pouco logado |

## Armazenamento / partições

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| Dynamic partitions / mapper | Confirmado | system/vendor/product/odm via dm-* (L6 + pós-restore) |
| Mount system (RO) | Confirmado | Pós-restore: mount ext4 OK no TWRP |
| Mount vendor (RO) | Confirmado | Pós-restore |
| Mount product (RO) | Confirmado | Pós-restore |
| Mount odm (RO) | Confirmado | Pós-restore |
| Mount metadata (`md_udc`) | Confirmado | ext4; p17 `metadata` GPT não usar |
| Mount userdata | Não funcional (pré-wipe) / Não testado (pós-wipe+FBE) | Antes: FS/cripto inválidos; agora userdata nova FBE stock — decrypt TWRP ainda não validado |
| Identificação by-name | Confirmado | GPT completa em L5/L6 |
| RW controlado em lógicas | Não testado | Só RO exercitado de propósito |

## Criptografia

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| Flags FBE no fstab/BoardConfig | Parcialmente funcional | L6+: policy v2 + aes-256-xts/cts; stock fstab usa `fileencryption=aes-256-xts` |
| Props crypto | Parcialmente funcional | `ro.crypto.type=file`, filenames `aes-256-cts` (stock e TWRP) |
| Keymaster HAL no recovery | Não funcional | L9: linker/ABI `PureSoftKeymasterContext`; `keymaster_ver=''` |
| Trustonic MobiCore no recovery | Parcialmente funcional | L9: `mcDriverDaemon` sobe (exec direta); `ctl.start` bloqueado SELinux; RPMB errors |
| Gatekeeper no recovery | Parcialmente funcional | Processo sobe; HAL/`lshal` não confirmado |
| Decrypt userdata (FBE) | Não funcional | L9: `fscrypt_initialize_systemwide_keys` fail; sem wipe tentado |
| Compat. chaves stock | Não testado | Userdata atual gerada pelo stock pós-wipe — cenário ideal para reteste |
| Bypass cripto | Não suportado | Explicitamente fora de escopo |

## USB

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| ADB recovery | Confirmado | L5/L6 |
| ADB sideload | Parcialmente funcional | Apareceu em transições; fluxo formal pouco documentado |
| MTP | Parcialmente funcional | Funções gadget presentes; útil limitado sem `/data` |
| Detecção connect/disconnect | Confirmado | Logs USB L5/L6 |
| Transferência arquivos (adb push/pull) | Confirmado | Usado no restore (dd streams / push) |
| OTG storage | Não testado | Path sysfs OK; **sem pendrive** nos testes |

## MicroSD

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| Host sysfs mmc1 | Confirmado | `externdevice/mmc_host/mmc1` |
| Detecção cartão | Não testado | Sem cartão físico → sem `mmcblk1` |
| Mount / R/W / backup | Não testado | Pendente mídia |

## Operações recovery

| Recurso | Estado | Evidência / nota |
|---------|--------|------------------|
| Backup | Não testado | UI/flags backup=1 em boot/recovery/dtbo; não exercitado ponta a ponta |
| Restore | Não testado | Idem |
| Wipe seletivo | Parcialmente funcional | Cache/dalvik/data usados no restore (autorizado); não é “feature validada” genérica |
| Install ZIP | Não testado | |
| Flash imagem (UI) | Não testado | `flashimg=1` em boot/recovery/dtbo |
| GSI / dynamic aware | Parcialmente funcional | `PRODUCT_USE_DYNAMIC_PARTITIONS`; fastbootd binário no ramdisk; **sem** reboot→fastbootd estável no L6 |
| Terminal | Confirmado | adb shell + UI |
| File manager | Parcialmente funcional | UI; escopo limitado sem storages montados |
| Logs | Confirmado | `/tmp/recovery.log`, pulls em `logs/` |
| Fastbootd from recovery | Não funcional | L6: `reboot fastboot` não listado no ORS; tentativa via LK deixou BCB `boot-fastboot` |

## Build / manutenção

| Recurso | Estado | Nota |
|---------|--------|------|
| Build Mint | Confirmado | `scripts/build-recovery-mint.sh` / mint-repro L8 |
| Artefatos versionados L5–L8 | Confirmado | hashes preservados |
| Rollback recovery | Confirmado | flash L5/L6 ou dump stock recovery |

## Resumo executivo

| Área | Situação |
|------|----------|
| Recovery “que liga” | **Feito** (L6) |
| Recovery “ferramenta completa” | **Em aberto** — storage externo, backup, ZIP, decrypt |
| Bloqueador principal | **FBE/Trustonic no recovery** + testes com mídia física |
| Próximo gate | Aceitar estratégia L6+L8→L9 (`TWRP-FINAL-ROADMAP.md`) e validar Trustonic **com autorização de flash** |
