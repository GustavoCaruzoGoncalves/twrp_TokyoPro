# Investigação de recuperação do vendor — TECTOY ON (5029Y / TokyoPro)

**Data:** 2026-12-11  
**Método:** somente leitura via TWRP Level 6 (`EYDYTOAQAYLROBWO`) + dump `adb exec-out dd`  
**Regra:** nenhum format/wipe/flash de vendor, super, userdata, recovery2, preloader, lk, boot, vbmeta, NVRAM.

## Resumo executivo

| Partição lógica | Tamanho | Estado | Conteúdo |
|---|---:|---|---|
| `system` (dm-1) | ~3,53 GiB | **Montável ext4** | **GSI Android 13** Phh/ponces (`tdgsi_arm64_ab` / `treble_arm64_bvN`), **não** stock TECTOY |
| `vendor` (dm-2) | ~532 MiB | **Não montável** (`Invalid argument`) | Primeiros **64 MiB zerados** (superbloco destruído); a partir de ~64 MiB há **dados remanescentes** MediaTek/Trustonic |
| `odm` (dm-0) | ~1,6 MiB | **Montável ext4** | Stub stock TECTOY: `build.prop` + VINTF + SELinux; **sem** bins Trustonic |

Conclusão: o “Android corrompido” não é só falha de boot — o `system` foi substituído por GSI e o `vendor` teve a estrutura de filesystem destruída. Ainda assim, **há remanescentes recuperáveis** do vendor original no mapper.

## Identidade ODM (stock remanescente)

Arquivo: `artifacts/vendor_recovery_20261211/odm_extract/etc/build.prop`

```
ro.product.odm.brand= TECTOY
ro.product.odm.device= TokyoPro
ro.product.odm.manufacturer=TCL
ro.product.odm.model= TECTOY_5029Y
ro.odm.build.id=QP1A.190711.020
ro.odm.build.version.release=10
ro.odm.build.version.sdk=29
ro.odm.build.version.incremental=v4FBP-0
ro.odm.build.date=Mon Dec 12 10:23:17 CST 2022
```

VINTF inclui manifests explícitos `manifest_5029Yeu5029ytectoy_{ss,dsds}.xml` — confirma SKU TECTOY na família TCL/Alcatel 5029Y.

Dump ODM:

- Arquivo: `artifacts/vendor_recovery_20261211/dumps/odm_mapper.img`
- SHA-256: `1dde6c578a9354f79f9e51caf95ecd5f1b80939ff7c9d7e930f959e6a96faa67`

## System = GSI (não stock)

`artifacts/vendor_recovery_20261211/gsi-system-build.prop`:

- Fingerprint: `google/tdgsi_arm64_ab/tdgsi_arm64_ab:13/TQ3A.230805.001/1658:userdebug/test-keys`
- SDK 33 / Android 13, `ro.build.user=ponces`, flavor `treble_arm64_bvN`
- Diretório `phh/` presente no system-as-root

Isso explica boot quebrado do “Android original” e a ausência de HALs de vendor no runtime do sistema.

## Vendor — evidência de dano + remanescentes

### Dump RO preservado

| Item | Valor |
|---|---|
| Arquivo | `artifacts/vendor_recovery_20261211/dumps/vendor_mapper.img` |
| Tamanho | 557 842 519 bytes |
| SHA-256 | `ef08bd72b6ac6158913b6e56dabaf0caff5b8536db5d686234f711dacf2c4ae3` |

### MD5 de blocos 1 MiB

| Offset | MD5 | Interpretação |
|---|---|---|
| 0 MiB | `b6d81b360a5672d80c27430f39153e2c` | = 1 MiB de zeros |
| 32 MiB | idem | zeros |
| 64 MiB | `39c489625352c9cd980c54a91bee0cf7` | dados reais (ELF/unwind) |
| 96 MiB | `3adb4f7675105059c35aa2b72efba602` | dados reais |
| 224 MiB | `e428358cf3909713d39a29817abc9061` | strings `vendor/mediatek/...` |

Sem superbloco ext4 no início → `mount` falha. Conteúdo posterior ainda carrega símbolos Trustonic.

### Componentes identificados por strings (dump)

Caminhos / nomes encontrados (lista parcial; inventário em `carved/inventory.txt`):

- `/vendor/bin/mcDriverDaemon`
- `/vendor/app/mcRegistry/*.drbin` (vários UUIDs)
- `/vendor/bin/hw/android.hardware.keymaster` + `3.0-service.trustonic.rc` / `4.0-service.trustonic.rc`
- `/vendor/bin/hw/android.hardware.gatekeeper`
- `/vendor/bin/hw/vendor.trustonic.tee`
- `/vendor/bin/hw/vendor.trustonic.teeregistry`
- `/vendor/etc/init/trustonic.rc`
- `libMcClient.so`, `libTEECommon`, `kmsetkey.trustonic`
- `ro.vendor.mtk_trustonic_tee_support`
- fontes MTK: `trustzone/trustonic/.../mobicore/common/410/`

### ELF carving (candidatos)

Em `artifacts/vendor_recovery_20261211/carved/`:

- `elf_*_libMcClient_candidate_*.so` (4 candidatos; o maior ~1,5 MiB)

**Limitação:** carving de filesystem destruído **não** reconstitui um `vendor.img` montável completo nem garante `mcRegistry`/TA corretos. Serve como prova de presença e para comparação com firmware público.

## Firmware público (ainda não baixado/validado no workspace)

Família compatível: **Alcatel 3L 2020 (5029Y)** / TCL MT6765 Android 10 `QP1A.190711.020`.

| Fonte | Notas |
|---|---|
| [romdevelopers — Alcatel_5029Y_RU_…_01007.7z](https://romdevelopers.com/index.php?a=downloads&b=file&id=164283) | ~3,55 GiB; board MT6765; patch 2021-07-05 |
| [AndroidFileHost — Alcatel-3L-2020-5029Y.rar](https://androidfilehost.com/?fid=15664248565197208698) | MD5 citado `97cf376577db29426049bd5546c9ef90` |
| [upfirmware — Tectoy TokyoPro 5029Y](https://upfirmware.com/post/tectoy-on-128gb-tokyopro-5029y) | Página agregadora; **validar** antes de usar |
| GSMHosting logs 5029Y | Build stock `v4F4M-0` (Alcatel); ODM local é `v4FBP-0` (TECTOY) — mesma linha QP1A, incremental diferente |

**Antes de usar qualquer blob:** validar modelo/SKU, `super`/`vendor` unpack, ABI arm64, presença Trustonic, e **não** flashar userdata/NVRAM. Preferir extrair só `vendor`/`odm` para TWRP.

## Separação de hipóteses

| Hipótese | Evidência |
|---|---|
| Falha só da TWRP (fstab) | **Refutada como causa única** — vendor mapper sem FS válido; system é GSI |
| Vendor ausente/incompatível | **Confirmada** — 64 MiB iniciais zerados; mount impossível |
| Componentes Trustonic nunca existiram | **Refutada** — strings/ELF no dump |
| Precisa firmware stock para stack completa | **Provável** — mcRegistry/TAs/serviços além do que o carving garante |

## Próximos passos (vendor)

1. Baixar firmware Alcatel/TECTOY 5029Y `QP1A.190711.020` e validar hash.
2. Extrair `vendor.img` / logical vendor; comparar strings com dump local.
3. Se match Trustonic 410 + keymaster 3.0/4.0: preparar integração experimental no ramdisk TWRP (Level 7+), sem flash automático.
4. Preservar dumps atuais; nunca sobrescrever Level 5/6.
