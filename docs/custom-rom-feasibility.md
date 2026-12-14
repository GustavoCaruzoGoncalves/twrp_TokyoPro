# Viabilidade de Custom ROM — TECTOY ON (TokyoPro / 5029Y)

**Data:** 2026-12-11  
**Escopo:** estudo paralelo à TWRP. **Nenhuma** alteração em system/vendor/boot nesta etapa.

## Contexto

- Stock Android 10 (ODM: `QP1A.190711.020`, incremental `v4FBP-0`, TCL/TECTOY).
- No aparelho hoje: **GSI A13** em `system` + **vendor FS destruído** + userdata aparentando zerada.
- Sem ROM stock completa local; firmware Alcatel 5029Y público candidato.

Decrypt de userdata antiga e boot de ROM nova são **problemas independentes**. Wipe/format de data (só com autorização futura) seria necessário para ROM limpa — **não** fazer agora.

## Treble / GSI

| Item | Evidência |
|---|---|
| Treble | Família TCL 5029Y é Project Treble; GSI A13 **já foi** escrita no `system` |
| Resultado GSI | System sobe como imagem; **vendor morto** → HALs ausentes → boot Android incompleto |
| Próximo teste GSI | Só após **vendor stock válido** restaurado (ou vendor port compatível) |

Recomendação: primeiro recuperar `vendor` (+ `odm`) stock; depois testar GSI (Phh/Lineage GSI) com slot A/B conforme LP.

## Arquitetura observada

| Camada | Estado |
|---|---|
| SoC | MT6765 / Helio P22 (`ro.hardware=mt6762` board name comum) |
| Kernel | Prebuilt recovery/boot MTK; cmdline `JRD_VERSION_MARK_…` |
| Super / LP | Dinâmico: `system`, `vendor`, `odm` (+ nomes `_a/_b` no metadata) |
| VNDK | Stock Android 10 → VNDK 29 esperado no vendor |
| VINTF/FCM | ODM traz manifests multi-SKU 5028/5029; HALs rádio/NFC/SE no ODM overlay |
| AVB | `vbmeta*` presentes; recovery custom usa test-keys / flags 3 em builds TWRP |
| DTB/DTBO | Prebuilts no device tree TWRP; dump stock em `artifacts/device_dump_*` |

## HALs / drivers

- Trustonic TEE (kernel nodes vivos; userspace no vendor danificado).
- MediaTek rádio (`mtkradioex`), câmera (`mtkcam` strings no vendor remnant), PowerVR GPU strings.
- Sem vendor montável → inventário HAL incompleto até unpack de firmware.

## Caminhos de Custom ROM (ordem sugerida)

1. **TWRP estável** (atual) — backup/flash seletivo.
2. **Recuperar vendor stock** de firmware 5029Y validado (sem tocar userdata).
3. **Teste GSI** com vendor restaurado (Android 10/11/13 GSI conforme VNDK).
4. **Device tree Lineage/crDroid** separado (`device/TCL/TokyoPro` ROM tree ≠ recovery tree).
5. Build kernel próprio só se sources forem obtidos (hoje: prebuilt).

## Riscos

- Flash de `super`/vendor errado → brick lógico (mitigar com mtkclient dumps).
- AVB / Orange state já unlocked — ainda assim vbmeta importa.
- NVRAM/IMEI: nunca incluir em experimentos de ROM.
- Trustonic/RPMB: ROM nova pode recriar FBE; **não** recupera dados antigos se userdata zerada.

## Veredito inicial

**Viável**, com dependência crítica de **vendor stock**. O aparelho já demonstrou aceitar GSI no `system`, o que é sinal Treble positivo. Bloqueio atual = vendor. Custom ROM deve ser **repositório/projeto separado** da TWRP.
