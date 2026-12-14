# BUILD-AND-TEST-REPORT — fase Full Dev (arranque)

**Data:** 2026-12-14  
**Build 9.18.0:** **ainda não produzida** nesta entrega (auditoria + roadmap primeiro, conforme missão).

## O que foi feito (HOST)

| Item | Resultado |
|---|---|
| `POST-9.17.13-ROLLBACK-PIN` | PASS (relatório 9.17.13 atualizado) |
| Matriz de funcionalidades | `FEATURE-MATRIX.md` |
| Análise FBE | `FBE-ROOT-CAUSE-ANALYSIS.md` |
| Compatibilidade FBE | `FBE-COMPATIBILITY-REPORT.md` |
| Roadmap | `IMPLEMENTATION-ROADMAP.md` |
| Safety | `SECURITY-AND-SAFETY.md` |
| Evidências live (só leitura) | `evidence/live-android-crypto.txt`, fstab FOTA vs live |

## Leituras não destrutivas no aparelho

Permitidas nesta fase (sem flash/wipe): `getprop`, `mount`, leitura fstab vendor, listagens `/data` metadata.  
**Não** executado: flash, format, escrita persist, RPMB, alteração fstab live.

## Regressões a preservar (referência 9.17.13)

| Capacidade | Hash / evidência |
|---|---|
| MTP-FULL-PASS | `a21cfd96…` candidata; relatório device-test |
| Stock final | `b3d2457f…` |
| Persist RO | fstab + touch RO |

## Próximo build offline (quando implementada Fase 1)

Checklist mínimo:

1. Compilar `recoveryimage` 32 MiB  
2. SHA-256 + manifest em `logs/twrp-full-dev/builds/`  
3. Strings: MTP exclusive-open intacto  
4. Persist RO intacto  
5. Sem wipe scripts novos  
6. Simulações MTP + fixtures crypto detection  
7. Diff vs 9.17.13 limitado ao âmbito declarado  

**Flash:** só com `NEXT-HARDWARE-TEST.md` + auth explícita.
