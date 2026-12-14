# Level 9.15 — Index (Trustonic deferred start + persist RW gate)

* ==References====External links==
**Logs:** `logs/level9.15/` · **Testes:** `tests/level9.15/`  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img`  
**Base:** L9.12-exp (`a84c7306…b37940`) — **intacta**

## Documentos

| Doc | Content |
|-----|----------|
| [INIT-AUDIT](LEVEL9.15-INIT-AUDIT.md) | Triggers and boot paths |
| [DEFERRED-START](LEVEL9.15-DEFERRED-START.md) | Single controller and sequence |
| [PERSIST-RW-GATE](LEVEL9.15-PERSIST-RW-GATE.md) | Physical Gate RW |
| [READINESS](LEVEL9.15-READINESS.md) | Properties and semantics |
| [TESTS](LEVEL9.15-TESTS.md) | Cobertura de testes |
| [BUILD](LEVEL9.15-BUILD.md) | Artefacto + SHA-256 |
| [NEXT-STEPS](LEVEL9.15-NEXT-STEPS.md) | Flash posterior (auth separada) |

## Problema L9.14 (causa)

Persist Mounted RO → Trustonic auto-start (~5.7s) → format partition 1 failure → TEE HALTED → remount late RW (ADB ~11s) does not recover.

## Solution L9.15

`on fs/post-fs` → **only** `tokyopro tee controller` → mounts persist **RW** → physical proof → SFS4 diag → `bootstrap authorized=1` → starts Trustonic **once**.

Removido: `on property:tokyopro.persist.ready=1 → start trustonic_*`.

## Criteria (summary)

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Triggers antecipados identificados? | **Sim** |
| 2 | Caminhos alternativos bloqueados? | **Sim** (disabled + stock-disabled + auth gate) |
| 3 | Persist RW antes do Trustonic? | **Sim** (controlador) |
| 4 | Controlador idempotente? | **Sim** (`bootstrapped` + `ctl.busy`) |
| 5 | Risco restart loop? | **Low**(services disabled; no trigger ready; standard init supervision if crash post-start) |
| 6 | SFS4 diagnosis? | **Sim** (`diag_sfs4_magic`) |
| 7 | Independente do ADB? | **Sim** |
| 8 | Testes passaram? | **Sim** (23+11 + AUDIT_OK) |
| 9 | Ramdisk auditado? | **Sim** (tree + imagem) |
| 10 | Imagem compilou? | **Sim** |
| 11 | SHA-256? | `01c461948206d4a136b7f6a272a06dfd43fa876969f8be30c5d84e853469d15d` |
| 12 | Procedimento HW? | ver NEXT-STEPS (`reboot-recovery`; sem Android stock) |

## Garantias desta etapa

- L9.12 remains recovery on the device (no flash L9.15)
- No partition saved
- Backup host `logs/level9.14-rw-initialization/evidence-pre-rw/` intacto
- Without RPMB / userdata / metadata / AVB
