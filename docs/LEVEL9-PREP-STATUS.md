# TWRP Level 9-prep — status

**Imagem canônica:** `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img`  
**Espelho datado:** `builds/mint-repro/twrp-TokyoPro-20261211-172219-level9-prep.img`  
**SHA-256:** `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f`  
**Tamanho:** 33 554 432 (32 MiB)  
**Versão runtime:** `3.7.1_12-TokyoPro-level9-prep`  
**Flash:** **autorizado e executado 2026-12-11** (somente `recovery`)  
**Recovery no aparelho:** Level 9-prep (`5531b619…d65f`)  
**Validação:** `docs/LEVEL9-HARDWARE-VALIDATION.md`  

## Objetivo

Recovery experimental que **preserva a estabilidade comprovada do Level 6** e empacota o **payload Trustonic do Level 8** em modo **opt-in**, preparado para testes de TEE/Keymaster **após** autorização de flash.

## Validações de build (host)

| Check | Resultado |
|-------|-----------|
| Tamanho 32 MiB | OK |
| Header v2 / magic ANDROID! | OK |
| Kernel = prebuilt (`e0d40b7c…`) | OK |
| DTB/DTBO presentes no bootimg | OK (`dtb_size=104406`, `recovery_dtbo_size=51614`) |
| Ramdisk gzip + cpio | OK |
| `mcDriverDaemon` no ramdisk | OK |
| Keymaster/gatekeeper/tee/teeregistry bins | OK |
| `init.recovery.trustonic.rc` com 5× `disabled` | OK |
| fstab: `md_udc`, FBE flags L6, SD/OTG paths L6 | OK |
| `ro.twrp.tokyopro.level=9-prep` | OK |
| Levels 5–8 SHA inalterados | OK |

## Diff vs Level 6 (comportamento)

| Item | Level 6 | Level 9-prep |
|------|---------|--------------|
| Kernel / DTB / DTBO | prebuilt | **igual** |
| UI / tema / brilho / offsets | portrait_hdpi, Y=54 | **igual** |
| ADB / USB init MTK | configfs + exclude default USB init | **igual** |
| fstab mount lines | L6 | **iguais** (só comentários atualizados vs stock) |
| FBE BoardConfig flags | CRYPTO_FBE + policy 2 | **iguais** |
| MicroSD / OTG sysfs paths | externdevice/mmc1*, mt_usb* | **iguais** |
| Trustonic vendor/ | ausente | **presente, serviços disabled** |
| Version string | `…-level6-exp` | `…-level9-prep` |

## Diff vs Level 8

| Item | Level 8 | Level 9-prep |
|------|---------|--------------|
| Trustonic payload | seletivo disabled | **mesmo modelo** |
| fstab comentários | legado GSI/vendor quebrado | **alinhado stock v4FBP-0** |
| Identificação | level8-exp | level9-prep + prop `ro.twrp.tokyopro.level` |
| Validação device | nunca | ainda **pendente** (sem flash) |

## Comparação fstab × stock `v4FBP-0`

Fonte stock: `/vendor/etc/fstab.mt6765` (ADB 2026-12-11).

| Montagem | Stock | TWRP L9-prep |
|----------|-------|--------------|
| `/metadata` | `by-name/md_udc` ext4 | **igual** |
| `/data` | f2fs `fileencryption=aes-256-xts` | f2fs `aes-256-xts:aes-256-cts:v2` (**L6**; filenames via prop `aes-256-cts`) |
| system/vendor/product/odm | logical | **igual** |
| MicroSD | `externdevice*` vold | `externdevice/mmc_host/mmc1*` (path L6 validado) |
| OTG | (vold USB) | `mt_usb/musb-hdrc*` |

Decisão: **não** alterar a string FBE L6 nesta prep — muda só com evidência de decrypt.

## Inventário Trustonic (no ramdisk)

### Serviços init (`init.recovery.trustonic.rc`) — todos `disabled`

| Service name | Binário |
|--------------|---------|
| `mobicore` | `/vendor/bin/mcDriverDaemon` (+ TAs `-r` subset) |
| `trustonic_keymaster` | `/vendor/bin/hw/android.hardware.keymaster@4.0-service.trustonic` |
| `trustonic_gatekeeper` | `/vendor/bin/hw/android.hardware.gatekeeper@1.0-service` |
| `trustonic_tee` | `/vendor/bin/hw/vendor.trustonic.tee@1.0-service` |
| `trustonic_teeregistry` | `/vendor/bin/hw/vendor.trustonic.teeregistry@1.0-service` |

Também empacotado (não auto-start dedicado nesta rc):  
`vendor.mediatek.hardware.keymaster_attestation@1.1-service`, `kmsetkey_ca`.

### Bibliotecas vendor (seleção)

- `libMcClient.so`, `libTEECommon.so`
- `libkeymaster4.so` / support
- `kmsetkey.trustonic.so`, `libMcGatekeeper.so`
- `vendor.trustonic.tee@1.0.so`, `teeregistry@1.0.so`, `tee.tui@1.0.so`
- `app/mcRegistry/` — TAs presentes no stock (subset; sem widevine/fp extras ausentes)

### Dependências NEEDED (resumo)

- **mcDriverDaemon:** só bionic/`liblog`/`libc++` → esperado do ramdisk TWRP.
- **keymaster Trustonic:** `android.hardware.keymaster@4.0.so` + HIDL/`libhidlbase` + `libMcClient` + `libkeymaster4` (este último **SHIPPED** no vendor).
- **tee/teeregistry:** HIDL memory/allocator + binder — devem vir do system TWRP; **a confirmar em runtime**.

Presença de blobs **≠** decrypt funcional.

## Sequência de inicialização TEE/Keymaster (pós-flash autorizado)

```text
1. Boot Vol+ → confirmar UI L9 (sem regressão vs L6)
2. adb shell ls -l /dev/mobicore /dev/mobicore-user
3. adb shell setprop ctl.start mobicore
4. adb shell setprop ctl.start trustonic_tee
5. adb shell setprop ctl.start trustonic_teeregistry
6. adb shell setprop ctl.start trustonic_keymaster
7. (opcional) setprop ctl.start trustonic_gatekeeper
8. Verificar logs / keymaster_ver; tentar Mount Data SEM aceitar format
```

Se UI/ADB regredir: rollback imediato para L6.

## Instruções de teste (quando autorizado)

Ver checklist em `docs/TWRP-HARDWARE-TESTS.md` Ambiente C + sequência acima.  
**Não** wipe/format userdata nestes testes.

## Rollback

```bash
# LK fastboot (is-userspace: no), serial EYDYTOAQAYLROBWO confirmado:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
# SHA L6: 7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f
# NÃO flashar recovery2
```

Alternativa: milestone L5 `358e80f1…d2f18`.

## Pendências (pós-validação device)

- [x] Flash L9-prep + smoke paridade L6
- [x] mcDriverDaemon sobe (exec direta; ctl.start bloqueado SELinux)
- [ ] Keymaster HAL Trustonic (ABI + libs)
- [ ] libhidlmemory / tee HIDL
- [ ] FBE decrypt (keymaster_ver ainda vazio)
- [ ] SELinux file_contexts para ctl.start
- [ ] RPMB session errors
- [ ] MicroSD / OTG com mídia física
