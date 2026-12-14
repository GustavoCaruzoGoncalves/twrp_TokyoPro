# Validação hardware — TWRP Level 9-prep

**Data:** 2026-12-11 (~17:26–17:30 America/Sao_Paulo)  
**Serial:** `EYDYTOAQAYLROBWO` · TECTOY_5029Y · TokyoPro  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img`  
**SHA-256:** `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f`  
**Logs:** `logs/level9-flash-20261211/`  

## 1. Resultado da instalação

| Item | Resultado |
|------|-----------|
| Pré-checks (serial, hash, size 32 MiB, L6 backup) | OK |
| Modo | LK fastboot (`is-userspace: no`, `unlocked: yes`) |
| Comando | `fastboot -s EYDYTOAQAYLROBWO flash recovery …LEVEL9-prep.img` |
| Fastboot | Sending OKAY / Writing OKAY (1.718 s, exit 0) |
| Partições tocadas | **somente `recovery`** |
| `recovery` pós-flash SHA | `5531b619…d65f` (= artefato) |
| `recovery2` | `b3d2457f…61e6` stock — **intacto** |
| Wipe/format/userdata | **não executados** |

## 2. Smoke test

| Teste | Resultado |
|-------|-----------|
| Boot recovery | OK (`fastboot reboot recovery`) |
| `ro.twrp.version` | `3.7.1_12-TokyoPro-level9-prep` |
| `ro.twrp.tokyopro.level` | `9-prep` |
| Serial / model / device | EYDYTOAQAYLROBWO / TECTOY_5029Y / TokyoPro |
| fb0 + brilho | OK (`/dev/graphics/fb0`, brightness 125) |
| Touch | OK (`fts_ts`, `mtk-tpd`) |
| ADB | OK (`recovery`) |
| USB | `mtp,adb` + funções ffs/mtp/mass_storage |
| Mapper system/vendor/product/odm | Presentes; mount RO **OK** (stock v4FBP-0) |
| metadata `md_udc` | Mount RO OK |
| fstab L6 paths / FBE flags | Preservados |
| Bateria | 79% Charging |

## 3. Paridade com Level 6

**Sem regressão impeditiva.** UI/ADB/touch/montagens lógicas/fstab/SD-OTG paths equivalentes ou melhores (USB já em `mtp,adb`).  
Level 9 permanece instalado (rollback L6 **não** necessário).

## 4. Serviços Trustonic

| Serviço | ctl.start | Execução direta | Estado |
|---------|-----------|-----------------|--------|
| `mobicore` (`mcDriverDaemon`) | **Bloqueado** (SELinux label `rootfs`, sem domain transition) | **OK** — processo S; TEE carrega TAs (dmesg) | Parcialmente funcional |
| `trustonic_tee` | Bloqueado | **Falha linker:** `libhidlmemory.so` not found | Não funcional |
| `trustonic_teeregistry` | Bloqueado | **Falha linker:** `libhidlmemory.so` not found | Não funcional |
| `trustonic_keymaster` | Bloqueado | **Falha linker/ABI:** símbolo `PureSoftKeymasterContext` ausente (`libkeymaster4.so` stock vs soft KM TWRP) | Não funcional |
| `trustonic_gatekeeper` | Bloqueado | Processo **iniciou** (`binder_ioctl`); registro HAL não confirmado via `lshal` | Parcial / incerto |

**Kernel:** threads `tee_log` / `tee_scheduler` / `tee_irq_bh` ativos; `/dev/mobicore*` presentes.  
**RPMB:** `mcp_cmd: open session: res 4` / ERROR -16 repetido após daemon — investigar no próximo Level (pode impactar KM).

**hwservicemanager:** running.

## 5. Keymaster

- Manifest vendor keymaster: não encontrado → `keymaster_ver=''`
- HAL Trustonic não sobe (ABI/`libkeymaster4`)
- `fscrypt_initialize_systemwide_keys returned fail` (×3)

## 6. Descriptografia FBE

| Esperado | Resultado |
|----------|-----------|
| keymaster_ver preenchido | **Não** (`''`) |
| fscrypt systemwide keys | **Falhou** |
| `ro.crypto.state` | permanece `encrypted` |
| `twrp mount /data` | Reportou “Mounted” (FS f2fs acessível) mas **sem** decrypt de chaves FBE |
| Acesso a dados de usuário cifrados | **Não validado / não alcançado** |
| Format/wipe | **Não** |

Conclusão: **FBE decrypt legítima ainda não funcional.** Causa raiz: stack Keymaster Trustonic incompleta no recovery (libs + SELinux init + possível RPMB).

## 7. MicroSD / OTG

| Item | Resultado |
|------|-----------|
| Host mmc1 sysfs | Presente |
| `mmcblk1` | Ausente — **sem cartão** |
| Host usb1 sysfs | Presente |
| `sd*` | Ausente — **sem pendrive** |
| R/W mídia | **Não testado** (pendente mídia física) |

## 8. Problemas e pendências

1. SELinux: bins vendor no ramdisk como `u:object_r:rootfs:s0` → `ctl.start` recusado mesmo permissive.  
2. Falta `libhidlmemory.so` (e possivelmente mais HIDL) no ramdisk.  
3. Incompatibilidade `libkeymaster4.so` stock ↔ soft keymaster TWRP (`PureSoftKeymasterContext`).  
4. RPMB session errors com daemon ativo.  
5. `/data/vendor/mcRegistry` inacessível sem decrypt (`Required key not available`) — usar persist tmp OK para teste.  
6. MicroSD/OTG com mídia física.  
7. Empacotar policy SELinux / `file_contexts` para serviços Trustonic no próximo build.

## 9. Recomendação próximo Level (L9.1 / L10)

Priorizar **Keymaster funcional no recovery**, nesta ordem:

1. Incluir `libhidlmemory.so` (+ deps HIDL missing) no ramdisk.  
2. Resolver ABI keymaster: alinhar `libkeymaster4*.so` / não misturar PureSoft com Trustonic, ou usar apenas stack stock coerente.  
3. Corrigir labels SELinux (`file_contexts` + domínio recovery) para `ctl.start` funcionar.  
4. Diagnosticar RPMB/open session res 4.  
5. Retestar FBE **sem wipe**.  
6. Manter L9-prep como recovery instalado se estável; ou documentar L9.1 experimental sem sobrescrever este artefato.

**Não** avançar features de backup/ZIP sobre `/data` até T3 decrypt (ver Trustonic doc).
