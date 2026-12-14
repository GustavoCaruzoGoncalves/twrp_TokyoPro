# Layout de partições — TokyoPro / 5029Y

## Evidência local (fastbootd)

Ver `docs/device-inventory.md` e `logs/fastboot-getvar-all-*.txt`.

Resumo operacional:

1. **Não é A/B** (`slot-count: 0`).
2. Usa **super / dynamic partitions** (`system`, `vendor`, `odm` lógicas).
3. Tem **boot** e **boot2** (32 MiB cada) — típico dual-boot MTK/TCL.
4. **Não publica** `recovery` em fastbootd, mas o fstab legado e scatters de `k62v1_64_bsp` incluem `recovery`/`recovery2`.

## Layout esperado (scatter referência k62v1_64_bsp / MT6765)

Com base em scatter público de projeto `k62v1_64_bsp` (Alcatel/TCL 5029):

| Partição | Tamanho típico | Notas |
|---|---:|---|
| preloader | 0x40000 | EMMC_BOOT1 — **nunca flashar sem necessidade** |
| boot_para | 0x100000 | |
| **recovery** | **0x2000000** | Alvo principal de TWRP |
| para | 0x80000 | misc |
| lk / lk2 | 0x100000 | Little Kernel — crítico |
| **boot** | **0x2000000** | Kernel + ramdisk Android |
| tee1 / tee2 | ~0x500000 | TrustZone — **não tocar** |
| super | variável | dynamic partitions |
| userdata | restante | F2FS + FBE no fstab legado |

Endereços absolutos do scatter de referência **não devem ser usados às cegas** sem confirmar com dump GPT do aparelho físico.

## Implicações para TWRP

- Flash alvo recomendado (quando seguro): partição **`recovery`** (32 MiB), não `boot`.
- `boot2` **não** é substituto comprovado de recovery neste modelo.
- Dump físico 2026-12-11: **`recovery` ≡ `recovery2`** (mesmo SHA-256). Preferir flashar só `recovery` e preservar `recovery2` stock.
- Em fastbootd atual, `fastboot flash recovery` pode falhar por partição não exposta; usar **LK fastboot** (`is-userspace: no`).
- Backup físico: `artifacts/device_dump_20261211-124527/` (ver `docs/permanent-install-authorization.md`).

## Volumes do fstab legado do repositório

O `recovery.fstab` atual veio de `fstab.in.mt6765` MediaTek e lista:

- logical: system, vendor, product, odm
- userdata F2FS + `fileencryption=aes-256-xts`
- metadata em `md_udc`
- `tctpersist` (específico TCL)
- recovery / recovery2 / boot / boot2 / dtbo / vbmeta*

Precisa ser revalidado contra GPT real após dump.
