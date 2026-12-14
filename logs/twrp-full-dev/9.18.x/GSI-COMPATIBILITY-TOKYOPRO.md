# GSI-COMPATIBILITY-TOKYOPRO

## Device Inventory (HOST evidence)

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

| Requisito | Result |
|---|---|
| ARM64 | Compatible (ABI) |
| Generic Treble | Treble=yes Device |
| Cabe em `system` logical | ** NO** (3.72 GiB > 2.33 GiB) |
| Cabe em `super` / main group | Sim em bytes brutos |
| Vendor API 29 + framework 37 | **Alto risco** |
| Binder / HIDL vs AIDL novos | Interfaces vendor 10 vs framework 17 — incompatibilidade esperada |
| SELinux policy | New domains vs old vendor |
| GMS services | Dependem de HALs/codecs/RIL presentes no vendor |
| Kernel | GSI 17 typically requires newer kernel/bindings |

## Veredito

**Do not declare bootable on TokyoPro.**
Architecture ARM64 + Treble are necessary but **insufficient**.
For any future attempt (only with explicit authorization): would require dynamic redesign (e.g. absorb product), ‘vbmeta’ disable verification, and still HAL/RIL/Trustonic/GMS failures are likely.

## Riscos Android 17 em vendor Android 10

1. Crash em `hwservicemanager` / interfaces em falta.  
2. RIL / IMS MediaTek do not expose HAL expected by framework 17.
3. Graphics / SurfaceFlinger/gralloc misaligned versions.
4. Keymaster/Gatekeeper/Trustonic — comportamento indefinido com system novo.  
5. SELinux denials massivos.  
6. GMS (Play Services) pode exigir features de platform ausentes.  
7. Oversize: flash “system only” impossible without resizing logic.

Boot rating: **NOT SUPPORTED** / **NOT TESTED** (forbidden at this stage).
