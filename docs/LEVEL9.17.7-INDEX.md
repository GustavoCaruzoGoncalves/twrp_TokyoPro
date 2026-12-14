# Level 9.17.7 — INDEX

## Objetivo

Corrigir os gaps P0/P1 da auditoria 9.17.6 **sem regressão** do baseline funcional:

- SELinux enforcing no domínio `recovery`
- `/sdcard` utilizável após FBE unlock
- Eliminar crash-loop do `keystore2`
- Eliminar retries inúteis de `Decrypt_DE`

## Baseline preservado

| Item | Valor |
|------|-------|
| Imagem | `builds/experimental/twrp-TokyoPro-LEVEL9.17.6-exp.img` |
| SHA-256 | `25a78185b680ddf8a7f1e766cab8b72ea2afe13de8ab9e92079ba8616ee446b4` |
| Status | **INTACTA** (não sobrescrita) |

## Imagem 9.17.7

| Item | Valor |
|------|-------|
| Experimental | `builds/experimental/twrp-TokyoPro-LEVEL9.17.7-exp.img` |
| Mint-repro | `builds/mint-repro/twrp-TokyoPro-*-LEVEL9.17.7-exp.img` |
| SHA-256 | ver `*.sha256` (host build) |
| Flash | **NÃO executado** — aguarda autorização |

## Documentos

| Doc | Tema |
|------|------|
| [SEPOLICY](LEVEL9.17.7-SEPOLICY.md) | AVC, causa raiz, política |
| [FBE](LEVEL9.17.7-FBE.md) | HIDL direto, boot sequence crypto |
| [SDCARD](LEVEL9.17.7-SDCARD.md) | Bind mount `/sdcard` |
| [KEYSTORE2](LEVEL9.17.7-KEYSTORE2.md) | Decisão Alt B |
| [BOOT-SEQUENCE](LEVEL9.17.7-BOOT-SEQUENCE.md) | Ordem de boot |
| [REGRESSION](LEVEL9.17.7-REGRESSION.md) | Matriz de testes |
| [SECURITY-AUDIT](LEVEL9.17.7-SECURITY-AUDIT.md) | Segurança |

## Restrições respeitadas

Sem flash · sem wipe · sem RPMB manual · 9.17.6 preservada · sem commit/push.
