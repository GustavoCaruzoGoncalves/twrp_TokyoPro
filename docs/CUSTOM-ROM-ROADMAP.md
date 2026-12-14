# Roadmap Custom ROM — TokyoPro

**Status:** baseline stock **restaurada e bootável** (`v4FBP-0`) — pronto para extrair vendor/DT; ainda **sem** full ROM build.  
**Preferência:** ROM sustentável específica (não só skin de GSI), com GSI como etapa intermediária de validação.  
**Restore:** ver `docs/STOCK-RESTORE-EXECUTION.md`.

## Workspace Mint

```
~/android/rom/
  device/tectoy/TokyoPro/     # DT AOSP/Lineage (a popular)
  kernel/tectoy/mt6765/       # fonte ou prebuilt
  vendor/tectoy/TokyoPro/     # blobs do vendor.img stock
  firmware/tectoy/TokyoPro/    # tee/modem/dtbo (symlink FOTA)
  recovery/ → twrp_TokyoPro
  common/
  build/scripts/
  docs/
  experimental/
```

TWRP bring-up permanece em `~/android/twrp_TokyoPro` + `~/android/twrp-src`.

## Baseline

| Camada | Stock | Notas |
|--------|-------|-------|
| SoC | MT6765 `k62v1_64_bsp` | ARM64 |
| OS | Android 10 / v4FBP-0 | FOTA validado |
| TEE | Trustonic | Stack no FOTA |
| Partitions | super, não-A/B | Confirmado |
| Kernel | boot.img A10 | Fonte OEM não confirmada |
| Vendor | A10 + Trustonic HALs | Restaurar antes de ROM séria |

## Estratégia recomendada (híbrida)

1. ~~Mint estável + hashes OK~~  
2. ~~Stock restore → Android 10 bootável~~ (**feito** 2026-12-11)  
3. **TWRP L8+** (TEE) quando autorizado.  
4. **GSI Treble** em vendor stock (smoke: boot, RIL, Wi‑Fi, keymaster).  
5. **Device tree próprio** mirando **A11–A13** (não pular para 15).  
6. Avaliar A14 só com VINTF/kernel/HALs fechados; A15 depois.

## Viabilidade por versão

| Versão | Viabilidade | Bloqueadores |
|--------|-------------|--------------|
| A10 stock | Alta | Flash conservador, AVB, super |
| A11–12 GSI/DT | Média–alta | Vendor A10, HIDL |
| A13 GSI/DT | Média | Já tentado com vendor quebrado; com vendor stock melhora |
| A14 | Baixa–média | AIDL HALs, kernel, VNDK |
| A15+ | Baixa agora | Kernel, TEE, sepolicy, FCM |

## Compatibilidade a investigar (não destrutivo)

- [ ] `compatibility_matrix` / VINTF / FCM stock  
- [ ] VNDK no vendor  
- [ ] Manifests HAL (HIDL vs AIDL)  
- [ ] SELinux stock vs custom  
- [ ] Kernel source TCL/MTK MT6765  
- [ ] DTB/DTBO vs boot  
- [ ] Trustonic + AVB em builds não-stock  

## Separação recovery vs ROM

- TWRP: produto recovery (`omni_TokyoPro` / flags TW_*).  
- ROM: `lineage_TokyoPro` / `aosp_TokyoPro` — **não** misturar BoardConfig TWRP.  
- Firmware RADIO/tee em pacote separado.

## AOSP vs Lineage vs GSI

| Opção | Papel |
|-------|-------|
| GSI (Phh/Treble) | Fase 0 — validação vendor |
| LineageOS | Base comunitária mais sustentável para device tree |
| AOSP puro | Mais trabalho; útil como referência |

**Não** escolher “o mais novo”. Priorizar vendor/kernel/VINTF reais do TokyoPro.

## Próximos passos (sem flash)

1. Extrair VINTF/HALs do `vendor.img`/`system.img` stock no Mint.  
2. Popular `vendor/tectoy/TokyoPro` a partir do FOTA (extract).  
3. Decidir target inicial (Lineage 18.1/19.1 ≈ A11/12 **ou** 20 ≈ A13).  
4. Só então `repo init` da ROM em `~/android/rom-src` (disco ≥200 GiB livres).
