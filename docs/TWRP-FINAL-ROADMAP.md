# Roadmap TWRP definitivo — TokyoPro (TECTOY ON)

**Data:** 2026-12-11  
**Fase:** finalização — **L9-prep instalado**; smoke OK; FBE/Trustonic HAL pendentes  
**Recovery instalada:** Level 9-prep (`5531b619…d65f`)  
**Android:** stock `v4FBP-0` bootável  
**Validação device:** `docs/LEVEL9-HARDWARE-VALIDATION.md`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img`  

Documentos irmãos:
- `docs/TWRP-FEATURE-MATRIX.md`
- `docs/TWRP-HARDWARE-TESTS.md`
- `docs/TRUSTONIC-RECOVERY-INTEGRATION.md`

---

## 1. Auditoria resumida da árvore

| Item | Estado atual (device tree Mint) |
|------|----------------------------------|
| Product | `omni_TokyoPro` / brand TECTOY / model `TECTOY_5029Y` |
| Platform | `mt6765`, bootloader name `MT6762`, arch arm64+arm |
| Kernel | **prebuilt** IvanIsOK/`k62v1` (`prebuilt/kernel`) header v2 |
| DTB / DTBO | `prebuilt/dtb.img`, `prebuilt/dtbo.img` |
| Super | dinâmico; lista `system vendor product odm`; não A/B |
| fstab | lógicas + `md_udc` como `/metadata`; FBE flags; SD/OTG paths reais |
| Crypto flags | `TW_INCLUDE_CRYPTO{,_FBE}`, `FBE_METADATA_DECRYPT`, `TW_USE_FSCRYPT_POLICY=2` |
| USB | `TW_EXCLUDE_DEFAULT_USB_INIT`; init MTK usb/configfs |
| Trustonic | `recovery/root/vendor/` (~6,1 MiB, 54 arquivos) + `init.recovery.trustonic.rc` (**disabled**) |
| Version string | `TW_DEVICE_VERSION := TokyoPro-level8-exp` (tree já em estado L8) |
| Exclusões | nano/bash/python/TWRP app/SuperSU off; toolbox on |

Kernel/DTB **não** mudam entre Levels 5–8 — as diferenças são ramdisk/flags/fstab/blobs.

---

## 2. Comparativo Levels 5–8

| Critério | L5 | L6 | L7 | L8 |
|----------|----|----|----|----|
| Artefato | milestone | experimental **instalado** | experimental | experimental |
| Boot UI/touch/ADB | **Confirmado** | **Confirmado** | Não testado em device | Não testado em device |
| fstab FBE + SD/OTG paths | parcial/legado | **OK** | = L6 + comentários | = L7 |
| Flags BoardConfig FBE | mínimo | **OK** | = L6 | = L6 |
| Diag `tokyopro_diag.sh` | não | não | sim | sim |
| Blobs Trustonic stock | não | não | não | **empacotados, disabled** |
| Decrypt userdata | falhou (sem stack + data ruim) | falhou (flags OK, sem TEE HAL) | n/a | **não provado** |
| Risco de regressão UI | baixo (baseline) | baixo (em produção) | baixo | médio (libs HIDL) |
| Papel | rollback de emergência | **recovery operacional atual** | ponte diag | candidata crypto |

### Escolha da base para a versão definitiva

**Não escolher L8 só por ser o mais novo.**

| Papel | Escolha | Motivo |
|-------|---------|--------|
| Baseline de estabilidade comprovada | **Level 6** | Única além de L5 com runtime validado no hardware; fstab/SD/OTG/FBE flags corretos |
| Rollback de emergência | **Level 5** | Milestone congelado, hash estável |
| Carga útil Trustonic | **Level 8 (seletiva)** | Única com stack stock empacotada; ainda **não** validada em device |
| Level 7 | Absorvido | Diag + docs; sem ganho estrutural além de L6 |

**Estratégia técnica:** construir a série **Level 9 / stable-candidate** como:

> **Level 6 (comportamento comprovado) + payload Trustonic Level 8 (mínimo, opt-in) + alinhamento pós-stock-restore**

Ou seja: o *device tree atual* (já L8) é o código de partida, mas o *critério de promoção* é “não regredir L6” e só então “habilitar crypto de verdade”.

---

## 3. Estratégia técnica (antes de mudanças grandes)

### Princípios

1. **Confiabilidade > features.** Nada entra no “final” sem estado na matriz.
2. **Compatibilidade com stock `v4FBP-0`.** Fingerprint, FBE, Trustonic e dynamic partitions reais.
3. **Decrypt legítimo** via Keymaster/TEE — sem bypass.
4. **L6 permanece instalado** até autorização explícita de flash.
5. Artefatos anteriores **intocados**; cada build com versão/data/SHA/changelog.

### Fases

#### Fase A — Documentação e alinhamento DT
- ~~Matriz + planos de teste~~
- ~~fstab comentários vs stock v4FBP-0~~
- ~~Inventário stock TEE/Keymaster~~

#### Fase B — Build Mint “L9-prep” **sem flash**
- ~~Compilado 2026-12-11~~ — `twrp-TokyoPro-LEVEL9-prep.img` / SHA `5531b619…d65f`
- Kernel prebuilt idêntico; Trustonic disabled; L5–L8 preservados
- Relatório: `docs/LEVEL9-PREP-STATUS.md`

#### Fase C — Validação L9-prep *(feita 2026-12-11)*
1. ~~Flash recovery L9-prep~~ OK  
2. ~~Smoke paridade L6~~ OK  
3. ~~TEE daemon opt-in~~ parcial (`mcDriverDaemon` OK; HALs falham)  
4. ~~FBE decrypt sem wipe~~ **falhou** (Keymaster)  
5. Rollback L6: **não necessário**

#### Fase D — Level 9.1 *(build pronta, sem flash)*
- SHA `18c21881…f17d` — validação: `docs/LEVEL9.1-FINAL-VALIDATION.md`

#### Fase D2 — Level 9.2 *(build pronta, sem flash)*
- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
  SHA `6975c5cf…76d1` — `docs/LEVEL9.2-STATUS.md`
- VINTF KM 4.0 + interfaces init + start `on fs` (sem `keymaster_ver` forçado)  
- Próximo: flash autorizado → confirmar descoberta + HAL + RPMB RO + fscrypt  

#### Fase E — Congelar “TWRP Final / stable”
- Matriz: decrypt + backup críticos em **Confirmado**  
- Milestone em `builds/milestones/`

---

## 4. Prioridades (ordem do usuário)

1. Confiabilidade (não regredir L6)
2. Compatibilidade stock `v4FBP-0`
3. FBE decrypt legítimo (Trustonic)
4. Backup / restore
5. ADB / MTP
6. MicroSD / OTG
7. ZIP / imagens / GSI-aware
8. Preparação Custom ROM (fastbootd, dynamic, AVB consciente)

---

## 5. O que **não** fazer agora

- Flash de L7/L8/L9 sem autorização
- Wipe / format / erase userdata
- Auto-start agressivo de todos os serviços Android no recovery
- Descartar L5–L8
- Declarar MicroSD/OTG/decrypt como OK sem teste real

---

## 6. Próximo passo concreto

**Aguarda autorização explícita de flash** do L9-prep.

Enquanto isso: MicroSD/OTG com mídia (em L6) e diff HIDL runtime podem avançar sem trocar recovery.

---

## 7. Riscos

| Risco | Mitigação |
|-------|-----------|
| Regressão UI ao puxar libs Trustonic | Serviços disabled; smoke L6-parity antes de start |
| HIDL/framework missing no ramdisk | Comparar NEEDED ELF vs libs TWRP; empacotar mínimo |
| FBE policy mismatch stock vs TWRP | Validar contra userdata **nova** pós-restore (chaves stock) |
| BCB `boot-fastboot` / recovery loop | Já documentado no restore; cuidado com `reboot fastboot` |
| Estouro 32 MiB | Manter exclusões; Trustonic seletivo |
