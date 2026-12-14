# Roadmap Custom ROM — TokyoPro

* *Status:** stock baseline **rested and bootable** (`v4FBP-0`) – ready to extract vendor/DT; still **without full ROM build.
* *Preference:** Specific sustainable ROM (not only GSI skin), with GSI as an intermediate validation step.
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
| OS | Android 10 / v4FBP-0 | Validated PHOTA |
| TEE | Trustonic | Stack no FOTA |
| Partitions | super, non-A/B | Confirmed |
| Kernel | boot.img A10 | Unconfirmed OEM Source |
| Vendor | A10 + Trustonic HALs | Restore before serious ROM |

## Recommended strategy (hybrid)

1. ~~Mint stable + hashes OK~~
2. ~~Stock restare → Android 10 bootable~~(**DONE** 2026-12-11)
3. **TWRP L8+** (TEE) when authorised.
4. **GSI Treble** in stock vendor (smoke: boot, RIL, Wi-Fi, keymaster).
5. * ==References====External links==
6. Evaluate A14 only with VINTF/kernel/HALs closed; A15 later.

## Viability per version

| Version | Viabilidade | Bloqueadores |
|--------|-------------|--------------|
| A10 stock | Alta | Flash conservador, AVB, super |
| A11–12 GSI/DT | Medium-high | Vendor A10, HIDL |
| A13 GSI/DT | Medium | Already tried with broken vendor; with stock vendor improves |
| A14 | Low–average | AIDL HALs, kernel, VNDK |
| A15+ | Baixa agora | Kernel, TEE, sepolicy, FCM |

## Compatibility to investigate (non-destructive)

- [ ] `compatibility_matrix` / VINTF / FCM stock  
- [ ] VNDK no vendor  
- [ ] Manifests HAL (HIDL vs AIDL)  
- [ ] SELinux stock vs custom  
- [ ] Kernel source TCL/MTK MT6765  
- [ ] DTB/DTBO vs boot
- [ ] Trustonic + AVB in non-stock builds

## Recovery vs ROM separation

- TWRP: produto recovery (`omni_TokyoPro` / flags TW_*).  
- ROM: `lineage TokyoPro` / `aosp TokyoPro` — **not**mix BoardConfig TWRP.
- Firmware RADIO/tee em pacote separado.

## AOSP vs Lineage vs GSI

| Option | Papel |
|-------|-------|
| GSI (Phh/Treble) | Phase 0 — Seller validation |
| LineageOS | More sustainable Community base for device tree |
| AOSP puro | More work; useful as a reference |

** No** choose “the youngest”. Priorize real TokyoPro vendor/kernel/VINTF.

## Next steps (no flash)

1. Extrair VINTF/HALs do `vendor.img`/`system.img` stock no Mint.  
2. Popular `vendor/tectoy/TokyoPro` a partir do FOTA (extract).  
3. Decidir target inicial (Lineage 18.1/19.1 ≈ A11/12 **ou** 20 ≈ A13).  
4. Only then 'repo init' of the ROM in `~/android/rom-src` (disco ≥200 GiB free).
