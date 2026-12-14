# Level 9.10 — Flash recovery-only L9.6 + readback + hashes RO

**Data:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO` · modelo `TECTOY_5029Y`  
**Logs:** `logs/level9.10-recovery-flash/`  
**Autorização:** flash exclusivo em `recovery` (prompt L9.10)

## 1. Imagens (pré-flash)

| Imagem | Tamanho | SHA-256 | Resultado |
|--------|--------:|---------|-----------|
| L9.6 `builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img` | 33554432 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` | **MATCH** |
| L9.4 rollback `…LEVEL9.4-exp.img` | 33554432 | `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3` | **MATCH** |

## 2. Destino físico

| Campo | Valor |
|-------|-------|
| Fastboot partition | `recovery` |
| `partition-size:recovery` | `0x2000000` (32 MiB) |
| Block | `/dev/block/by-name/recovery` → **`/dev/block/mmcblk0p4`** |
| Bootloader | LK (`is-userspace: no`), unlocked |

**Não gravadas:** recovery2, boot, boot2, super, persist, userdata, metadata, RPMB.

## 3. Backup pré-flash

| Método | Resultado |
|--------|-----------|
| `fastboot fetch` | não suportado neste LK |
| `dd` via stock shell | Permission denied (user build) |
| Rollback L9.4 íntegro | **sim** (SHA MATCH) |

Limitação registada; flash prosseguiu com rollback disponível.

## 4. Flash

```
fastboot flash recovery …/LEVEL9.6-exp.img
Sending 'recovery' (32768 KB) OKAY
Writing 'recovery' OKAY
flash_rc=0
```

## 5. Readback

| Campo | Valor |
|-------|-------|
| Método | `dd if=/dev/block/by-name/recovery` (32 MiB) sob TWRP |
| Artefato | `logs/level9.10-recovery-flash/backup/recovery-post-l96-readback.img` |
| SHA-256 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |
| Resultado | **READBACK_MATCH** |

## 6. Boot TWRP

| Prop | Valor |
|------|-------|
| `ro.twrp.tokyopro.level` | `9.6-exp` |
| `ro.twrp.version` | `3.7.1_12-TokyoPro-level9.6-exp` |
| `ro.product.model` | `TECTOY_5029Y` |
| Confusão com stock | **não** (`sys.boot_completed` vazio; level presente) |

## 7. Persist RO

| Campo | Valor |
|-------|-------|
| Física | `/dev/block/mmcblk0p22` (= `by-name/persist`) |
| Mount | `/mnt/vendor/persist` |
| FS | ext4 |
| Opções | `ro,seclabel,nosuid,nodev,noexec,noatime,data=ordered` |
| tmpfs | **não** |
| RW | **não** |

## 8. Hashes RO (L9.10)

Paths reais (não na raiz da persist):

| Arquivo | Bytes | Owner:Group | Mode | mtime | SHA-256 |
|---------|------:|-------------|------|-------|---------|
| `mcRegistry/Store_1.tf` | 4096 | system:system | 0600 | 2021-12-31 19:49:26 | `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` |
| `backup/00000000.authtokcont` | 152 | system:system | 0600 | 2019-12-31 18:07:39 | `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` |

`/mnt/vendor/persist/Store_1.tf` (raiz) **não existe** — ficheiro em `mcRegistry/`.

## 9. Comparação

| Arquivo | Referência pré-stock (L9.5/9.6 RO) | L9.10 TWRP RO (após boots stock L9.8/9.9) | Resultado |
|---------|-----------------------------------|---------------------------------------------|-----------|
| Store_1.tf | 18432 B · `d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` | 4096 B · `2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d` | **MISMATCH** |
| authtokcont | 152 B · hash completo não arquivado no gate L9.6 | 152 B · `1b708f7b35db89e2e55ec218215b36fe4882630613f069339218f808ab032630` | tamanho **MATCH**; hash histórico incompleto |

**Stock live SHA:** indisponível em L9.8 (sem root). Interpretação: **Caso B** — o Store **mudou** após uso normal do Android stock (persist RW + Trustonic operacional). Não se tentou “corrigir” ficheiros.

## 10. Rollback

**Não executado.** L9.6 inicializou; readback MATCH; coleta RO concluída.

## 11. Estado final

| Item | Estado |
|------|--------|
| Recovery | **L9.6** permanece gravada |
| Persist escrita nesta etapa | **nenhuma** (só RO) |
| RPMB escrita | **nenhuma** |
| Outras partições | **não modificadas** |
| Userdata / metadata | **intactos** |

## Conclusão

Flash recovery-only + readback OK. Persist física RO comprovada. Hashes coletados. `Store_1.tf` diverge da referência pré-stock (tamanho e SHA), consistente com escrita legítima do Trustonic no stock — reforça L9.8 (RO no TWRP vs RW no stock), sem autorização para RW/experimentos de escrita.
