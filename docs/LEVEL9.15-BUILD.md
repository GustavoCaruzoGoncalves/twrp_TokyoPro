# Level 9.15 — Build

**Identidade:** TWRP TokyoPro LEVEL9.15 EXP  
**Artefacto:** `builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img`  
**Cópia timestamped:** `builds/mint-repro/twrp-TokyoPro-20261213-005157-level9.15-exp.img`  
**Tamanho:** 33554432 B (32 MiB)  
**SHA-256:** `01c461948206d4a136b7f6a272a06dfd43fa876969f8be30c5d84e853469d15d`  
**Log:** `logs/level9.15/03-build.log`  
**Audit imagem:** `logs/level9.15/02-audit-image.txt` → **AUDIT_OK**  
**Flash:** **NÃO** realizado

## Pré-build

| Check | Resultado |
|-------|-----------|
| Unit tests (gate RW) | PASS (23) |
| Deferred init tests | PASS (11) |
| Audit tree | AUDIT_OK |
| Audit ramdisk imagem | AUDIT_OK |
| Persist RW no controller | confirmado |
| Sem trigger ready→Trustonic | confirmado |
| Sem escrita automática registry | confirmado |
| L9.12 experimental | **intacta** (`a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940`) |
| evidence-pre-rw Store | **intacta** (`2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d`) |

## Versão

- `ro.twrp.tokyopro.level=9.15-exp`
- `TW_DEVICE_VERSION=TokyoPro-level9.15-exp`

## Alterações principais no ramdisk

- `tokyopro_tee_controller.sh` (novo)
- `init.recovery.trustonic.rc` (deferred; sem property ready start)
- `tokyopro_persist_mount.sh` (RW; sem start Trustonic)
- `tokyopro_trustonic_start.sh` (auth-gated)
