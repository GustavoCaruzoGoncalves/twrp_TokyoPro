# Plano de restauração stock — TECTOY ON

**Status:** **EXECUTADO** em 2026-12-11 — Android stock `v4FBP-0` bootável.  
**Relatório:** `docs/STOCK-RESTORE-EXECUTION.md`  
**Pacote Mint:** `~/firmware/5029Y-GB7TBRF2_4FBPTYP0`  
**Scatter:** `MT6765_Android_scatter.txt` / `K4FBP0P0CX00.sca`  
**Plataforma:** MT6765 / `k62v1_64_bsp` / dinâmico / **não A/B**

## Ferramentas candidatas

| Ferramenta | Uso | Nota |
|---|---|---|
| mtkclient (Mint) | Escrita seletiva | Preferível; dumps já feitos com ele |
| fastboot / fastbootd | Partições expostas pelo LK | Logical via fastbootd quando em userspace |
| SP Flash Tool + scatter | Download mode | **Evitar Format All / Firmware Upgrade** |
| Mobile Upgrade S / Gotu2 | OEM assistida | Menos controle |

## Física vs lógica

- Partições físicas no scatter: `preloader`, `lk`/`lk2`, `boot`/`boot2`, `recovery`/`recovery2`, `dtbo`, `tee*`, `vbmeta*`, `super` (+ header), modem/`md1img`, firmwares SCP/SSPM/SPMFW, etc.
- Lógicas (dynamic / super): `system`, `vendor`, `product`, `odm`, (`oem` conforme layout TCL).
- **Não** assumir que toda `.img` do pacote deve ir via SPFT “Download only” sem mapear o método.

### Estratégia preferida (quando autorizado)

1. Preferir **fastbootd** para logicals (`system`/`vendor`/`product`/`odm`/`oem`) **ou** montar `super.img` com `lpunpack`/`lpmake` a partir das sparse + `superheader`.
2. Físicas críticas de OS: `boot`, `dtbo`, `vbmeta*`, `tee`, `md1img` (+ coprocessadores se necessário).
3. Manter TWRP (L5/L6) em `recovery` até validar boot Android stock.

## Restaurar (quando autorizado)

| Partição | Arquivo | Motivo |
|---|---|---|
| vendor | `vendor.img` | FS/HALs/Trustonic |
| system | `system.img` | Remover GSI; voltar A10 stock |
| odm / product / oem | imgs FOTA | Treble stock alinhado |
| boot (+ boot2 se política) | `boot.img` | Kernel/ramdisk stock |
| dtbo | `dtbo.img` | Overlay DT |
| vbmeta* | `vbmeta*.img` | AVB coerente com o conjunto |
| tee | `tee.img` | Trustonic firmware |
| md1img (+ scp/sspm/spmfw) | imgs | Modem / firmwares MTK |

## NÃO tocar (estratégia conservadora — **confirmada**)

| Partição | Motivo |
|---|---|
| nvram / nvdata / nvcfg | IMEI, calibração |
| userdata | Dados do usuário |
| metadata / md_udc | FBE metadata |
| preloader / lk / lk2 | BootROM/LK — só se brick de bootloader |
| recovery2 | Emergência |
| efuse / simlock / proinfo / frp / protect* / persist / tctpersist | Risco permanente / OEM |

**Format All: proibido.**

## AVB / VBMeta

- Bootloader desbloqueado não elimina necessidade de conjunto `vbmeta*` alinhado às imagens flashadas.
- Flash parcial sem vbmeta coerente → boot fail / orange state.

## Super / dynamic

- Pacote traz logicals sparse **e** `superheader.img` — típico TCL/MTK.
- Antes de qualquer escrita: decidir **método A** (logical fastbootd) vs **método B** (super reassembled).
- Validar tamanhos LP (vendor sparse vs extents no device).

## Sequência conservadora (só após autorização)

1. Backup RO final (mtkclient): GPT, boot*, recovery*, vbmeta*, dtbo, super/logicals, nvram*, persist*, metadata.
2. Manter TWRP funcional.
3. Escrever logicals stock: vendor → odm → system → product → (oem).
4. Escrever boot + dtbo + tee + vbmeta*.
5. **Não** userdata/metadata/nvram/preloader/LK/recovery2.
6. Reboot system; se falhar → TWRP/fastboot restore.
7. Só então decidir recovery stock vs manter TWRP.

## Compatibilidade das imagens

- Recovery FOTA SHA = dump aparelho → stock recovery íntegro (não obrigatório gravar agora).
- Vendor/ODM/system/product do FOTA = baseline Trustonic + VINTF A10.
- Userdata stub no pacote **não** deve ser usada para “restaurar dados”.

## Autorização / execução

Restauração seletiva + wipe de userdata/`md_udc`/cache autorizados e executados em 2026-12-11.  
Detalhes, hashes, comandos e testes: `docs/STOCK-RESTORE-EXECUTION.md`.
