# Level 9.16 — Índice (estabilidade / KM4 / FBE)

**Imagem validada:** TWRP TokyoPro **9.15.3-exp**  
**SHA-256:** `1ca09d3f742d65fbe78d3e7592a035c06d1b28ed4f8d5322dd8ac1198086ed96` (MATCH host)  
**Flash nesta etapa:** não (exceto ciclos via LK `reboot-recovery` sem regravar)  
**Logs:** `logs/level9.16/` · **Testes:** `tests/level9.16/`

## Documentos

| Doc | Conteúdo |
|------|----------|
| [STABILITY](LEVEL9.16-STABILITY.md) | 3 boots via LK |
| [TRUSTONIC](LEVEL9.16-TRUSTONIC.md) | SWd / partition 1 |
| [KEYMASTER](LEVEL9.16-KEYMASTER.md) | KM4 |
| [FBE-FSCRYPT](LEVEL9.16-FBE-FSCRYPT.md) | FBE / fscrypt |
| [RPMB](LEVEL9.16-RPMB.md) | RPMB RO |
| [RECOVERY-FUNCTIONS](LEVEL9.16-RECOVERY-FUNCTIONS.md) | UI/ADB/MTP/… |
| [SECURITY-AUDIT](LEVEL9.16-SECURITY-AUDIT.md) | Auditoria 9.15.3 |
| [NEXT-STEPS](LEVEL9.16-NEXT-STEPS.md) | L9.17 |

## Critérios (resumo)

| # | Item | Classificação |
|---|------|---------------|
| 1 | Trustonic após 3 reinícios | **PASS** (daemon/swd/km/res4) |
| 2 | Secure World operacional | **PASS** (TA KM/GK; sem HALTED) |
| 3 | Keymaster HIDL registado | **INCONCLUSIVE** (sem `lshal`; processo+VINTF+TA sim) |
| 4 | Kinibi KM4 responde | **INCONCLUSIVE** (TA up; sem op. API não destrutiva) |
| 5 | FBE reconhecido | **PASS** |
| 6 | fscrypt v2 | **PASS** (config/props; kernel FS_ENCRYPTION) |
| 7 | UI credencial | **NOT TESTED** |
| 8 | Descriptografia CE | **FAIL** / parcial (nomes FBE opacos; sem users) |
| 9 | RPMB estável | **PASS** (`mc_ret=0` nos ciclos) |
| 10 | Persist estado | **PASS** (RW p22; auth 152) |
| 11 | Partition 1 estável | **FAIL** (reformat **cada** boot) |
| 12 | mcRegistry íntegro | **INCONCLUSIVE** (path OK; Store reescrito) |
| 13 | MicroSD/OTG físicos | **NOT TESTED** |
| 14 | ADB/MTP | **PASS** (`mtp,adb`) |
| 15 | Dynamic partitions | **PASS** (`dm-0..3`, prop true) |
| 16 | Erro crítico remanescente | **PASS** com ressalvas (reformat STH2; keystore2 loop) |

## Garantias

- Imagem L9.15.3 **preservada** (não sobrescrita)
- Sem format userdata/metadata · sem wipe · sem escrita RPMB manual · sem alteração de chaves
- Sem commit/push · Trustonic args **não** alterados nesta etapa
