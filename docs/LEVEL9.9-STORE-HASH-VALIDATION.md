# Level 9.9 — Store_1.tf / authtokcont hash validation

**Estado:** CONCLUÍDO via **L9.10** (flash recovery-only autorizado).  
**Data:** 2026-12-11  
**Logs L9.9 (boot temp):** `logs/level9.9-store-hash-validation/`  
**Logs L9.10 (flash + hashes):** `logs/level9.10-recovery-flash/`  
**Relatório flash:** [LEVEL9.10-FLASH-AND-READBACK.md](LEVEL9.10-FLASH-AND-READBACK.md)

## Identificação

| Campo | Valor |
|-------|-------|
| Serial | `EYDYTOAQAYLROBWO` |
| Modelo | `TECTOY_5029Y` |
| Imagem L9.6 | SHA `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |

## Método de inicialização

| Tentativa | Resultado |
|-----------|-----------|
| L9.9 `fastboot boot` | Protocolo OKAY → **stock**, não TWRP |
| L9.10 `fastboot flash recovery` (autorizado) | OKAY + **READBACK_MATCH** → TWRP `9.6-exp` |

## Persist RO (L9.10)

`/dev/block/mmcblk0p22` → `/mnt/vendor/persist` ext4 **`ro,nosuid,nodev,noexec,noatime`** — física, sem tmpfs.

## Hashes TWRP RO

| Arquivo | Bytes | SHA-256 |
|---------|------:|---------|
| `mcRegistry/Store_1.tf` | 4096 | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| `backup/00000000.authtokcont` | 152 | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

Nota: path real é `mcRegistry/Store_1.tf`, não a raiz da persist.

## Comparação

| Arquivo | Hash referência pré-stock (L9.5/9.6) | Hash TWRP RO pós-stock (L9.10) | Resultado |
|---------|-------------------------------------|--------------------------------|-----------|
| Store_1.tf | `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` (18432 B) | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` (4096 B) | **MISMATCH** |
| authtokcont | 152 B (hash completo não no gate) | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` (152 B) | tamanho MATCH |

**Interpretação (Caso B):** Store alterado pelo uso normal do Android stock (Trustonic + persist RW). Sem tentativa de correção/recriação.

## Critérios §9

1. TWRP L9.6 comprovada — **sim**  
2. Persist física RO — **sim**  
3. Hashes dos dois ficheiros — **sim**  
4. Comparação com referência — **sim**  
5. Documentação — **sim**

## Escrita

Flash **apenas** `recovery`. Sem escrita em persist/RPMB/userdata/metadata/outras partições. Recovery final: **L9.6** (sem rollback).
