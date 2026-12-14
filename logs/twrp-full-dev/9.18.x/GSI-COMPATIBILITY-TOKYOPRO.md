# GSI-COMPATIBILITY-TOKYOPRO

## Inventário dispositivo (evidência HOST)

| Prop / recurso | TokyoPro stock v4FBP-0 |
|---|---|
| ABI | arm64-v8a, armeabi-v7a, armeabi |
| Treble | `ro.treble.enabled=true` |
| VNDK | 29 |
| Shipping / first API | 29 (Android 10) |
| Dynamic partitions | true |
| Super | 4789895168 B (~4.46 GiB) |
| system (logical) | ~2497888256 B (~2.33 GiB) |
| product (logical) | ~1655918592 B |
| vendor (logical) | ~427597824 B |
| Kernel / HAL | MediaTek MT6765 vendor Android 10 |

## GSI Android 17 GMS

| Requisito | Resultado |
|---|---|
| ARM64 | Compatível (ABI) |
| Treble genérico | Dispositivo Treble=yes |
| Cabe em `system` logical | **NÃO** (3.72 GiB > 2.33 GiB) |
| Cabe em `super` / main group | Sim em bytes brutos |
| Vendor API 29 + framework 37 | **Alto risco** |
| Binder / HIDL vs AIDL novos | Interfaces vendor 10 vs framework 17 — incompatibilidade esperada |
| SELinux policy | Domínios novos vs vendor antigo |
| GMS services | Dependem de HALs/codecs/RIL presentes no vendor |
| Kernel | GSI 17 tipicamente exige kernel/bindings mais novos |

## Veredito

**NÃO declarar bootável no TokyoPro.**  
Arquitectura ARM64 + Treble são necessários mas **insuficientes**.  
Para eventual tentativa futura (só com autorização explícita): exigiria redesenho dynamic (ex.: absorver product), `vbmeta` disable verification, e ainda assim falhas de HAL/RIL/Trustonic/GMS são prováveis.

## Riscos Android 17 em vendor Android 10

1. Crash em `hwservicemanager` / interfaces em falta.  
2. RIL / IMS MediaTek não expõem HAL esperado pelo framework 17.  
3. Graphics / SurfaceFlinger / gralloc versões desalinhadas.  
4. Keymaster/Gatekeeper/Trustonic — comportamento indefinido com system novo.  
5. SELinux denials massivos.  
6. GMS (Play Services) pode exigir features de platform ausentes.  
7. Oversize: flash “system only” impossível sem redimensionar logical.

Classificação boot: **NOT SUPPORTED** / **NOT TESTED** (proibido nesta fase).
