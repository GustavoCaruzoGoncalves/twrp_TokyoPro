# Execução da restauração stock — TECTOY ON (TokyoPro)

**Status:** concluída com boot Android stock `v4FBP-0`  
**Data:** 2026-12-11  
**Horário (local):** ~16:47–17:15 (America/Sao_Paulo)  
**Operador:** restauração seletiva autorizada via prompt explícito  

## Identificação do aparelho

| Campo | Valor |
|-------|-------|
| Serial USB/ADB | `EYDYTOAQAYLROBWO` |
| Modelo | `TECTOY_5029Y` / TECTOY ON |
| Device | `TokyoPro` |
| Fabricante / marca | TCL / TECTOY |
| CUREF | `5029Y-GB7TBRF2` |
| Plataforma | MT6765 / `k62v1_64_bsp` |
| Bootloader | desbloqueado (`orange`, `flash.locked=0`) |

## Firmware utilizado

| Campo | Valor |
|-------|-------|
| Pacote | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| Build | `v4FBP-0` |
| Fingerprint pós-boot | `TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys` |
| Android | 10 (API 29) |

## Pré-checagens

- Planos lidos: `STOCK-RESTORE-PLAN.md`, `FIRMWARE-INTEGRITY.md`
- Manifesto SHA-256 Mint: imagens críticas **OK** (`manifest.json` mismatch esperado)
- Recovery FOTA = dump original (`b3d2457f…61e6`)
- Backups `TokyoPro_20261211-124527` íntegros
- Estado inicial: TWRP **Level 6** em recovery (`7f5be058…ee7f`), bateria ~45–48% carregando
- Serial confirmado via USB sysfs + ADB (`TECTOY_5029Y`)

## Estratégia escolhida

1. Gravar `superheader.img` stock no início de `super` (restaura LP metadata: odm/product/system/vendor).
2. Em TWRP, gravar lógicas via `/dev/block/mapper/*` (método B do plano — fastbootd indisponível neste TWRP; LK não cabe `product`).
3. Gravar físicas: `oem`, `boot`, `dtbo`, `tee1`/`tee2`, `vbmeta*`.
4. **Não** gravar `recovery` (manter TWRP L6), `recovery2`, preloader, LK, nvram, persist.
5. Após falha de boot com userdata corrompida: wipe autorizado de userdata + `md_udc` + cache.
6. Limpar BCB em `para` (`boot-fastboot` residual) para permitir boot Android.

## Hashes das imagens FOTA (origem)

| Arquivo | SHA-256 |
|---------|---------|
| boot.img | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` |
| dtbo.img | `ce6740d3b08f9598710c82345808dd57229cc5f5f9d4bcc91cd22cdee39a5810` |
| tee.img | `fcf878f688d2ace92c6191adc425c4026d9418f30e84529e727fb5547bdd5868` |
| vbmeta.img | `e65706448e61bf6b37f1b6dd7eabd5ad1c8d838d5dcce9b5214ae7112f27fc41` |
| vbmeta_system.img | `f1d7027053f0e82e7e2c8ff4bf51675ea5461c8a7352705ebcd62d44fb4389c0` |
| vbmeta_vendor.img | `183bd75a3f3029d0fdb6b386310a5bf8d14c7a73ba032bac2c8a13f7d8dc748f` |
| vendor.img | `15427b603eb687e26b087caca275d602d6ba12ab63651b943899d1ce604a086c` |
| odm.img | `51eb52ad449f5373eb8fb84ae463d9e1c9e7b04aa59ec879998842cd1b8d933c` |
| system.img | `169aa6aeafc1483e1b2c7062a397f6b1b30890241105e2e62b0782c8b0bd73e5` |
| product.img | `d09e5ccd4e354aaa4d26c3f93fcdecda4c566c7be4a73baefb30fc092d7f2941` |
| oem.img | `9cfe9957718144228b778f1557cda6dc7566d86cba60f4dc18182ce9adacedc7` |
| superheader.img | `57800eea0c11a035d9d8e4129a6259e0922f0df4c55e47214de512f9797dcbe4` |

## Partições restauradas

| Destino | Origem | Método | Resultado |
|---------|--------|--------|-----------|
| super (header 1 MiB) | superheader.img | `dd` TWRP | OK (SHA header) |
| vendor (lógica) | vendor.img → raw | `dd` → mapper | OK (SHA raw) |
| odm (lógica) | odm.img → raw | `dd` → mapper | OK |
| system (lógica) | system.img → raw | `dd` → mapper | OK |
| product (lógica) | product.img → raw | `dd` → mapper | OK |
| oem | oem.img → raw | `dd` by-name | OK |
| boot | boot.img | `dd` by-name | OK |
| dtbo | dtbo.img | `dd` by-name | OK |
| tee1 / tee2 | tee.img | `dd` by-name | OK |
| vbmeta / vbmeta_system / vbmeta_vendor | vbmeta*.img | `dd` by-name | OK |

Tamanhos LP stock aplicados: odm `1613824`, product `1655918592`, system `2497888256`, vendor `427597824`.

## Partições preservadas (não tocadas no flash)

- `recovery` — TWRP L6 (`7f5be058…ee7f`) confirmado após gravações
- `recovery2` — stock (`b3d2457f…61e6`)
- `preloader`, `lk`, `lk2`
- `nvram`, `nvdata`, `nvcfg`
- `persist`, `protect1`/`protect2`, `tctpersist`
- `userdata` / `metadata` / `md_udc` / `cache` — **não** no flash; depois **wipe** autorizado (ver abaixo)

**Não flashados (fora da lista autorizada / desnecessários no momento):** `md1img`, `scp`, `sspm`, `spmfw`, `boot2`.

## Wipe pós-falha de boot (autorizado pelo usuário)

Userdata antiga estava corrompida (investigação prévia). Após restore, Android não completava boot até limpar dados.

Executado em TWRP:

1. `twrp wipe cache`
2. `twrp format data` → userdata F2FS montável (~110 GiB)
3. `mke2fs -t ext4` em `md_udc` (metadata stock)
4. cache já formatado pelo wipe TWRP

## BCB / `para`

`para` continha comando `boot-fastboot` (resíduo de tentativa `fastboot reboot fastboot`).  
Primeiros 64 bytes zerados → boot normal para Android.

## AVB

- vbmeta stock flags=`0` (verity ativo)
- Pós-boot: `verifiedbootstate=orange` (bootloader unlocked)
- dm-verity ativo: `system-verity`, `vendor-verity`, `product-verity`, `odm-verity` presentes

## Estado do recovery

| Partição | Conteúdo | SHA-256 |
|----------|----------|---------|
| recovery | TWRP 3.7.1 Level 6 | `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f` |
| recovery2 | stock FOTA | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |

Entrada TWRP: **Vol+ + Power** (procedimento já validado).

## Resultado do primeiro boot (após wipe + clear BCB)

- `sys.boot_completed=1`
- ADB device autorizado pelo usuário
- Build: `QP1A.190711.020` / `v4FBP-0` / Android 10
- Nome Bluetooth reportado: `TECTOY ON 128GB`

## Testes pós-restauração

| Item | Resultado |
|------|-----------|
| Identificação | OK — TokyoPro / TECTOY_5029Y / CUREF 5029Y-GB7TBRF2 |
| Versão / build | OK — Android 10, fingerprint v4FBP-0 |
| Boot completo | OK — `boot_completed=1` |
| Tela | OK — 720×1520 @ 320 dpi, display ON |
| Touch | OK — `fts_ts` + `mtk-tpd` enumerados |
| Armazenamento | OK — `/data` 110 G F2FS; system/vendor/product/odm montados com verity |
| Wi‑Fi | OK — habilitado (não associado a rede no momento do teste) |
| Bluetooth | OK — stack presente, OFF (nunca habilitado nesta userdata nova); MAC presente |
| Rede móvel | Parcial — RIL/`ccci_mdinit` running; SIM OUT_OF_SERVICE (sem SIM / não registrado no instante do teste) |
| Áudio | OK — serviço AudioFlinger/rotas presentes |
| Câmeras | OK — 5 devices adicionados pelo CameraService |
| Sensores | OK — accel, mag, orientation, proximity, significant_motion |
| USB / ADB | OK — `sys.usb.config=adb` |
| Lógicas | OK — mapper stock + verity |
| MediaTek | OK — `ccci_mdinit`, `nvram-hidl`, `thermal*` running |
| Trustonic TEE | OK — `tee-1-0`, `teeregistry-1-0` running; libs Trustonic no vendor |
| Gatekeeper | OK — `gatekeeperd` running; HALs gatekeeper presentes |
| Keymaster | OK — `kmsetkey.trustonic.so` / `keymaster_attestation` presentes no vendor |

Logs: `logs/stock-restore-20261211/`.

## Problemas encontrados

1. TWRP L6 sem `reboot fastboot` (fastbootd) — usado `dd` em mapper.
2. `fastboot reboot fastboot` a partir do LK deixou BCB `boot-fastboot` e atrasou boot Android.
3. Userdata corrompida impediu primeiro boot — resolvido com wipe autorizado.
4. Script `validate-firmware-mint.sh` referenciado na doc ainda não existia no tree; validação feita inline.

## Pendências

- Confirmar registro em rede móvel com SIM inserido.
- Testar associação Wi‑Fi e chamada/dados na prática do usuário.
- Revalidar entrada no TWRP (Vol++Power) após alguns ciclos de boot.
- Opcional: flash `md1img`/coprocessadores só se RIL falhar com SIM.
- Atualizar cold-storage / não commitar automaticamente (conforme pedido).

## Conclusão

Android stock oficial **`v4FBP-0`** restaurado e bootável no TECTOY ON, com **TWRP L6 preservado** em `recovery` e partições de identidade/calibração intocadas no flash. Base pronta para trabalho de Custom ROM.
