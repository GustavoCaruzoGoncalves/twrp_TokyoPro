# FEATURE-MATRIX — TokyoPro TWRP Full Dev

**Base validada:** 9.17.13 (`MTP-FULL-PASS`, PIN pós-rollback PASS)  
**Linha nova:** `9.18.0-FULL-DEV` (offline; **sem** flash autorizado)  
**Data:** 2026-12-14

Legenda:
- **PASS** — comprovado em hardware (ou offline com evidência forte e marcada).
- **PARTIAL** — código/infra existe; validação incompleta ou inconsistente com o firmware live.
- **NOT SUPPORTED** — incompatível / propositadamente desligado / não aplicável ao estado atual.
- **HW?** coluna: validado em hardware nesta geração (9.17.x)?

---

## Interface e operação

| Funcionalidade | Estado | HW? | Implementação | Dependências | Limitações | Offline | Riscos | Próxima ação |
|---|---|---|---|---|---|---|---|---|
| GUI | PASS | Sim | TWRP 12.1 theme portrait_hdpi | framebuffer | — | visual pack | baixo | regressão em cada build |
| Touch | PASS | Sim | mtk-tpd + fts_ts | kernel input | — | getevent logs | baixo | regressão |
| Navegação | PASS | Sim | pages main/main2 | GUI | — | — | baixo | — |
| Reinício Android | PARTIAL | Parcial | reboot action | LK | ciclo stock OK pós-rollback | — | médio | teste dedicado 9.18 |
| Reinício recovery | PARTIAL | Parcial | reboot recovery | — | usado em testes | — | baixo | documentar |
| Bootloader | PARTIAL | Não nesta série | reboot bootloader | LK | `fastboot boot` **não** suportado | — | médio | só fastboot flash se autorizado |
| Desligar | PARTIAL | Não | power off | — | não exercitado 9.17.13 | — | baixo | smoke HW futuro |
| Logs | PASS | Sim | `/tmp/recovery.log` | — | — | pull | baixo | — |
| Terminal | NOT SUPPORTED | — | `TW_EXCLUDE_BASH/NANO/PYTHON` | — | excluído no DT | — | — | decidir se reativar em 9.18 |
| ADB | PASS | Sim | ffs.adb + adbd | USB gadget | — | — | baixo | manter |
| MTP | PASS | Sim | f_mtp + exclusive-open fix 9.17.13 | `/dev/mtp_usb` | reconnect settle agressivo | sims | baixo | polish reconnect loop |

## Armazenamento

| Funcionalidade | Estado | HW? | Implementação | Dependências | Limitações | Offline | Riscos | Próxima ação |
|---|---|---|---|---|---|---|---|---|
| Montagem /data | PASS* | Sim* | f2fs userdata | fstab | *legível porque **unencrypted** live | — | alto se FBE real | alinhar detecção crypto |
| Desmontagem | PARTIAL | Não | TWRP std | — | — | — | médio | teste |
| Detecção partições | PASS | Sim | GPT by-name | — | dynamic super OK | — | baixo | — |
| Espaço disponível | PASS | Sim | Size/Used no log | — | — | — | baixo | — |
| FS ext4 | PASS | Sim | system/vendor/persist… | — | — | — | baixo | — |
| FS f2fs | PASS | Sim | userdata | kernel f2fs | — | — | médio | — |
| Backup | PARTIAL | Não 9.17.13 | TWRP backup engine | espaço | crypto flags enganosas | — | alto | plano 9.18 + HW |
| Restore | PARTIAL | Não | TWRP restore | backup válido | risco imagem errada | — | alto | validação seletiva |
| Integridade backup | PARTIAL | Não | digests TWRP | — | — | — | médio | habilitar checks |
| Acesso ficheiros | PASS | Sim | file manager + MTP | data montável | sem FBE | — | — | — |
| microSD | PARTIAL | Não | externdevice fstab | cartão | slot existe; não testado 9.17.13 | — | baixo | teste HW com cartão |
| Persist | PASS RO | Sim | fstab `fsflags=ro` | política RO | RW proibido | — | crítico se RW | manter RO até auth |

## Manutenção

| Funcionalidade | Estado | HW? | Implementação | Dependências | Limitações | Offline | Riscos | Próxima ação |
|---|---|---|---|---|---|---|---|---|
| ZIP install | PARTIAL | Não | updater-script engine | ZIP | não validado TokyoPro | unpack tests | alto | offline + HW controlado |
| Image flash (img) | PARTIAL | Não | dd helpers | tamanho partição | recovery já validado via adb+dd host | size/hash checks | alto | UI flash só com gates |
| ADB sideload | PARTIAL | Não | adbd sideload | USB | não testado | — | médio | teste HW |
| Wipe controlado | NOT SUPPORTED* | — | GUI presente | — | *proibido nesta fase; não validar | — | crítico | só com auth explícita |
| Format Data | NOT SUPPORTED* | — | GUI presente | — | *proibido; destruiria PIN/SP | — | crítico | bloqueado |
| FS repair | PARTIAL | Não | e2fsck/fsck.f2fs | tools | não exercitado | — | alto | critérios seguros |
| Reboot modes | PARTIAL | Parcial | actions | LK | ver acima | — | médio | matriz de ciclos |

## Criptografia / autenticação

| Funcionalidade | Estado | HW? | Implementação | Dependências | Limitações | Offline | Riscos | Próxima ação |
|---|---|---|---|---|---|---|---|---|
| Detecção FBE real | PARTIAL | Sim (falha útil) | fstab TWRP `fileencryption=…` | diverge do vendor live | reporta encrypted sem o ser | comparar fstab | alto | detecção por props/FS reais |
| Pedido PIN/senha crypto | NOT SUPPORTED (hoje) | Sim (ausência) | pages decrypt_* no tema | `TW_IS_ENCRYPTED` + não decrypted | **não mostrado**: data unencrypted + `Is_Decrypted` | análise log | — | ver FBE reports |
| Unlock CE/DE | NOT SUPPORTED | — | stub `tokyopro_fbe_unlock` recusa | KM/GK/vold/Trustonic | session RO | — | crítico | só após FBE real + auth |
| FDE | NOT SUPPORTED | — | — | fstab footer legado | live `encryptable=footer` sem crypto ativa | — | — | N/A |
| Trustonic TEE em recovery | PARTIAL | Histórico L9 | HALs + módulo Magisk no OS | RPMB/Store | `tee.swd=0`; unlock FBE stub | — | crítico | não improvisar |
| Lockscreen PIN (Android) | PASS | Sim | GK+SP+KM | Android OS | **≠** FBE | — | — | não confundir |

## USB

| Funcionalidade | Estado | HW? | Notas |
|---|---|---|---|
| MTP | PASS | Sim | 9.17.13 FULL |
| ADB + MTP | PASS | Sim | `mtp,adb` |
| Reconexão | PASS / PARTIAL polish | Sim | funciona; loop settle a melhorar |
| `fastboot boot` | NOT SUPPORTED | Sim (falha conhecida) | LK sem suporte |

---

## Resumo de estados

| PASS (HW) | PARTIAL | NOT SUPPORTED / bloqueado |
|---|---|---|
| GUI, Touch, Logs, ADB, MTP, partições, f2fs/ext4 mount, Persist RO, PIN Android (OS) | Backup/Restore/ZIP/Sideload/reboot modes/SD, FBE detect mismatch, Trustonic-in-recovery | Terminal tools excluídos, Format/Wipe (política), FBE unlock, FDE, fastboot boot, ecrã senha crypto (não aplicável ao baseline unencrypted) |
