# FINAL-PROJECT-STATUS — TWRP TokyoPro

**Estado:** linha **9.18.x CONGELADA**  
**Data de encerramento:** 2026-12-14  
**Dispositivo:** TECTOY ON TokyoPro 5029Y / MT6765 / k62v1_64_bsp  
**Firmware stock no aparelho:** v4FBP-0  
**Recovery no aparelho:** stock (`b3d2457f…`)

---

## Última candidata TWRP

| Campo | Valor |
|-------|-------|
| Ficheiro | `9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img` |
| SHA-256 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Tamanho | 33554432 |
| Base | TWRP 3.7.1_12 |
| Versão runtime | `3.7.1_12-TokyoPro-level9.18.1-FULL-DEV` |
| Autorização flash residual | **NÃO** — imagem experimental; aparelho voltou a stock |

---

## Sessão física 9.18.1 (resumo)

| Item | Resultado |
|------|-----------|
| Flash + readback | PASS |
| Boot / GUI / Touch / ADB | PASS |
| Persist RO | PASS |
| MTP (enum, xfer, hash, reconnect, exclusive-open) | PASS |
| Backup boot (imagem) | PASS (sem restore) |
| ADB Sideload TEST-ONLY | PASS |
| ZIP Install (ficheiro) | PARTIAL |
| Crypto | PARTIAL (`DETECTION_ERROR`) |
| Rollback stock | PASS |
| Android / Magisk 28.1 / Trustonic / TEE=0 | PASS |
| `POST-9.18.1-ROLLBACK-PIN` | **PASS** |

Relatório detalhado: `9.18.1/DEVICE-TEST-REPORT.md`

---

## Linha do tempo congelada (não modificar)

| Nível | SHA-256 | Nota |
|-------|---------|------|
| 9.17.11 | `ce428b9179bcf8b4e481fd31b8688dd7f5ea740e4c915bfe9796816dd606c024` | RO-inspect |
| 9.17.12 | `e75a2744002e59716faba8d79f29d3cc7b2b0a3d057bd559941db9fd5082c5e6` | RO-mtp (EBUSY) |
| 9.17.13 | `a21cfd968d262cf3145991ef1de28f6252337d8b9e2b1d95f3751134822a7203` | MTP-FULL-PASS |
| 9.18.0 | `fab6f91e9a861eb7294053b4a4085a96af25707a44f5c4e4d261ddfe0340410b` | crypto honesty + MTP polish (HOST) |
| 9.18.1 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` | backup/ZIP/sideload HW |
| Stock recovery | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` | v4FBP-0 — **instalada** |

---

## Estado do aparelho (proteção)

Confirmado no encerramento (leitura):

- `boot_completed=1`, modelo `TECTOY_5029Y`, incremental `v4FBP-0`
- Recovery stock hash `b3d2457f…`
- Magisk 28.1 + módulo `tokyopro_tee_fix` (validados na sessão)
- Mobicore / Keymaster Trustonic / Gatekeeper / TEE — PASS; TEE HALTED = 0
- PIN pós-rollback: **PASS**

**Não realizar flash, wipe, format ou restore sem nova autorização explícita.**

---

## Prioridade do projeto (após TWRP)

1. Kernel 4.19  
2. Custom ROM TokyoPro  

A TWRP permanece **infraestrutura de recuperação/instalação congelada**.  
Não misturar alterações de kernel/ROM neste tree sem necessidade técnica documentada.

---

## O que NÃO fazer automaticamente

- Não iniciar 9.18.2 / 9.19.0  
- Não “corrigir” FBE / crypto / ZIP / GSI sem pedido explícito  
- Não sobrescrever imagens ou relatórios imutáveis  
