# Level 9.15 — Índice (Trustonic deferred start + persist RW gate)

**Estado:** implementação + build experimental — **SEM FLASH**  
**Logs:** `logs/level9.15/` · **Testes:** `tests/level9.15/`  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img`  
**Base:** L9.12-exp (`a84c7306…b37940`) — **intacta**

## Documentos

| Doc | Conteúdo |
|-----|----------|
| [INIT-AUDIT](LEVEL9.15-INIT-AUDIT.md) | Triggers e caminhos de inicialização |
| [DEFERRED-START](LEVEL9.15-DEFERRED-START.md) | Controlador único e sequência |
| [PERSIST-RW-GATE](LEVEL9.15-PERSIST-RW-GATE.md) | Gate físico RW |
| [READINESS](LEVEL9.15-READINESS.md) | Propriedades e semântica |
| [TESTS](LEVEL9.15-TESTS.md) | Cobertura de testes |
| [BUILD](LEVEL9.15-BUILD.md) | Artefacto + SHA-256 |
| [NEXT-STEPS](LEVEL9.15-NEXT-STEPS.md) | Flash posterior (auth separada) |

## Problema L9.14 (causa)

Persist montada RO → Trustonic auto-start (~5,7s) → format partition 1 falha → TEE HALTED → remount RW tardio (ADB ~11s) não recupera.

## Solução L9.15

`on fs/post-fs` → **somente** `tokyopro_tee_controller` → monta persist **RW** → prova física → SFS4 diag → `bootstrap_authorized=1` → inicia Trustonic **uma vez**.

Removido: `on property:tokyopro.persist.ready=1 → start trustonic_*`.

## Critérios (resumo)

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Triggers antecipados identificados? | **Sim** |
| 2 | Caminhos alternativos bloqueados? | **Sim** (disabled + stock-disabled + auth gate) |
| 3 | Persist RW antes do Trustonic? | **Sim** (controlador) |
| 4 | Controlador idempotente? | **Sim** (`bootstrapped` + `ctl.busy`) |
| 5 | Risco restart loop? | **Baixo** (serviços disabled; sem trigger ready; supervisão init padrão se crash pós-start) |
| 6 | SFS4 diagnóstico? | **Sim** (`diag_sfs4_magic`) |
| 7 | Independente do ADB? | **Sim** |
| 8 | Testes passaram? | **Sim** (23+11 + AUDIT_OK) |
| 9 | Ramdisk auditado? | **Sim** (tree + imagem) |
| 10 | Imagem compilou? | **Sim** |
| 11 | SHA-256? | `01c461948206d4a136b7f6a272a06dfd43fa876969f8be30c5d84e853469d15d` |
| 12 | Procedimento HW? | ver NEXT-STEPS (`reboot-recovery`; sem Android stock) |

## Garantias desta etapa

- L9.12 permanece a recovery no aparelho (nenhum flash L9.15)
- Nenhuma partição gravada
- Backup host `logs/level9.14-rw-initialization/evidence-pre-rw/` intacto
- Sem escrita RPMB / userdata / metadata / AVB
