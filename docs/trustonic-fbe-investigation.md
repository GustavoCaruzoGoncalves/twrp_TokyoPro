# TECTOY ON (TokyoPro)

**Date:** 2026-12-11  
**Complementa:** `trustonic-fbe-research.md`, `vendor-recovery-investigation.md`, `userdata-filesystem-diagnosis.md`

## 1. Cadeia esperada de descriptografia FBE

1. Kernel exposes `/dev/mobicore`, `/dev/mobicore-user`, `/dev/rpmb0`
2. `mcDriverDaemon` + `mcRegistry` (TAs `.drbin`)
3. `vendor.trustonic.tee` / `teeregistry` (HIDL)
4. Keymaster Trustonic (`3.0` e/ou `4.0-service.trustonic`)
5. Gatekeeper Trustonic
6. keystore / vold / fscrypt policy v2
7. Metadata decrypt (`/metadata` = `md_udc`) + mount F2FS `/data`

## 2. What the hardware still displays (Level 6 runtime)

```
/dev/mobicore
/dev/mobicore-user
/dev/rpmb0
```

**Not present: `/dev/tei *`, `/dev/ut keymaster`, `/dev/tee0` (stack Microtrust/BeanPod).

The file `recovery/root/init.recovery. microtrust.rc` inherited from generic MTK tree ** does not correspond** to the nodes of this apparatus. The real TEE is **Trustonic MobiCore** (DTB/stock strings + devices).

Props observados em campanhas anteriores: `ro.crypto.type=file`, filenames `aes-256-cts:v2`, contents `aes-256-xts`; `keymaster_ver` vazio.

## 3. O que o vendor remanescente prova

No dump `vendor_mapper.img` (FS quebrado, dados a partir de ~64 MiB):

| Componente | Evidence |
|---|---|
| `libMcClient.so` | strings + ELF carved |
| `mcDriverDaemon` | strings de path |
| `mcRegistry` + `.drbin` | lista de UUIDs sob `/vendor/app/mcRegistry/` |
| Keymaster Trustonic | `3.0-service.trustonic.rc`, `4.0-service.trustonic.rc` |
| Gatekeeper | `/vendor/bin/hw/android.hardware.gatekeeper` |
| TEE HIDL | `vendor.trustonic.tee`, `vendor.trustonic.teeregistry` |
| Init | `/vendor/etc/init/trustonic.rc` |
| Prop | `ro.vendor.mtk_trustonic_tee_support` |
| ClientLib | path MTK `mobicore/common/410/` |

ClientLib Version **410** suggests stack Truckonic aligned to Android 10 MTK (compatible with ODM `sdk=29`).

## 4. Why TWRP does not decrypt

| Etapa | Status |
|---|---|
| Identificar FBE flags | OK (Level 6) |
| Montar `/metadata` (`md_udc`) | Okay physically; **Content only `lost+found`** |
| Montar F2FS userdata | Failure — see userdata diagnosis (partition appears zero) |
| Iniciar Trustonic userspace | ** Lack** — Vendor does not mount; blobs are not in ramdisk |
| Keymaster HAL | **Ausente** → `keymaster_ver` vazio |
| Obter chaves FBE | **Bloqueado** sem keymaster/TEE userspace + material em metadata/RPMB |

Duas barreiras independentes:

1. **Incomplete Trustonic Stack in recovery** (recoverable with right stock vendor / blobs).
2. **Userdata without superblock F2FS / samples = zeros** (not “only lack decrypt” — see doc userdata).

## 5. Hypothesis: original Android corruption

| Efeito | Connection with FBE |
|---|---|
| `system` = GSI A13 | Remove stock framework; do not remove TEE kernel, but remove Android dependencies |
| ‘solder’ FS destroyed | Remove `mcDriverDaemon`, keymaster, boot path mcRegistry |
| `/metadata` vazio | Sem key directories vold/FBE metadata |
| `userdata` zerada (amostras) | Sem filesystem para descriptografar |

Android corruption/replacement**explains** the absence of Keymaster/Trustonic userspace and decrypt failure ** Even with correct TWRP FBE flags**.
Separately: while restoring Trustonic, ** there is no current evidence of encrypted userdata intact**.

## 6. WHAT NOT TO DO

- Soft keymaster / bypass de criptografia
- Format/wipe userdata “para testar”
- Assuming Microtrust (`tei daemon`) is the TEE of this device
- Flashar vendor de outro modelo sem validar Trustonic 410 + SKU

## 7. What is missing to legitimately test decrypt

1. 'windor. Img` valid stock (firmware 5029Y `QP1A.190711.020` / TECTOY `v4FBP-0` preferred).
2. Empacotar no ramdisk TWRP: daemon, libs, `mcRegistry`, HALs, `trustonic.rc`.
3. Confirm `keymaster ver` 
4. Only then try decrypt — **se**userdata to return to valid F2FS (today does not present in the samples).

* *Critical note:** Recover services 
