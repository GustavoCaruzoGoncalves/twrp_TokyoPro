# TWRP Level 9.1 — status (investigação + build experimental)

**Data:** 2026-12-11  
**Base instalada no aparelho (sem flash L9.1):** Level 9-prep `5531b619…d65f`  
**Firmware referência:** stock `v4FBP-0` / CUREF `5029Y-GB7TBRF2`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` (**não flashado**)  
**Espelho:** `builds/mint-repro/twrp-TokyoPro-20261211-174314-level9.1-exp.img`  
**SHA-256:** `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d`  
**Tamanho:** 33 554 432 (32 MiB)  
**Versão runtime:** `3.7.1_12-TokyoPro-level9.1-exp`  
**Logs prep:** `logs/level9.1-prep-20261211/`  
**Blobs stock arquivados:** `artifacts/level9.1_stock_abi_20261211/`  

## 1. Causa de cada falha (L9-prep)

| Falha | Causa raiz (evidência) |
|-------|-------------------------|
| `libhidlmemory.so` not found | Ausente no ramdisk TWRP; tee/teeregistry NEEDED → stock `/system/lib64/libhidlmemory.so` (+ `android.hidl.memory@1.0`, token, allocator) |
| `PureSoftKeymasterContext` / `libkeymaster4` | Stock `vendor/lib64/libkeymaster4.so` exige ctor **sem args** `_ZN9keymaster24PureSoftKeymasterContextC1Ev` e `AndroidKeymaster(Context*, ulong)`. TWRP soft `libpuresoftkeymasterdevice.so` exporta só ctor `(KmVersion, security_level)`; `libkeymaster_portable` TWRP tem ctor **3 args**. ABI = AOSP novo ≠ VNDK-29/stock |
| `ctl.start` bloqueado | Init: binário `rootfs` **ou** (mesmo com `system_file`) **sem** `domain_transition` de `u:r:init:s0` quando `seclabel` não é honrado no caminho de start — mensagem AOSP `ComputeContextFromExecutable`. Tipos stock (`mobicore_exec`, …) **não mapeiam** na policy recovery (“left unmapped”) |
| `keymaster_ver=''` | HAL Trustonic não linkava; TWRP crypto não via KM 4.0 |
| `fscrypt_initialize_systemwide_keys` fail | Sem KM Trustonic operacional no momento do decrypt |
| RPMB `mcp_cmd open session res 4` / ERROR -16 | Presente com daemon ativo; nós `/dev/block/mmcblk0rpmb`, `/dev/rpmb0` existem (RO). Não escrita. Pode afetar KM TA após load |

## 2. Dependências identificadas (mínimas)

### HIDL (system, stock v4FBP-0)

- `libhidlmemory.so`
- `android.hidl.memory@1.0.so`
- `android.hidl.memory.token@1.0.so`
- `android.hidl.allocator@1.0.so`
- `hw/android.hidl.memory@1.0-impl.so`
- `libhidlallocatorutils.so` (auxiliar)
- bin: `android.hidl.allocator@1.0-service` (opt-in)

Já presentes no TWRP e reutilizados: `libhidlbase`, `libhidltransport`, `libhwbinder`, `libbinder`, `hwservicemanager`.

### Keymaster ABI (alinhar ao vendor Trustonic)

| Lib | Origem stock | SHA-256 (prep) |
|-----|--------------|----------------|
| `libpuresoftkeymasterdevice.so` | `system/lib64/vndk-29/` | `0f03768b…3097` |
| `libkeymaster_portable.so` | `system/lib64/` | `b43f6af7…c22c` |
| `libkeymaster_messages.so` | `system/lib64/` | `518ca208…0693` |
| `libkeymaster4.so` | vendor (já no L8/L9) | `154557c4…48fd` |

**Não** misturar PureSoft TWRP-12 com `libkeymaster4` OEM.

### Daemons / ordem

1. `android.hidl.allocator@1.0-service`  
2. `mcDriverDaemon` (+ TAs subset existentes)  
3. `vendor.trustonic.tee@1.0-service`  
4. `vendor.trustonic.teeregistry@1.0-service`  
5. `android.hardware.keymaster@4.0-service.trustonic`  
6. `android.hardware.gatekeeper@1.0-service` (opcional p/ FBE volume)

## 3. Correções implementadas (tree L9.1)

- Empacote HIDL mínimo em `recovery/root/system/lib64/` (+ allocator bin).
- Empacote stack ABI stock em `vendor/lib64/` **e** mirror em `system/lib64/` (evita shadow do soft TWRP).
- `sepolicy/file_contexts` — bins Trustonic/`mcRegistry` → `system_file` (não `rootfs`; não usa tipos stock inválidos no recovery).
- `tokyopro_trustonic_start.sh` + `setprop tokyopro.trustonic.start 1` (bypass confiável do `ctl.start`).
- `TW_DEVICE_VERSION=TokyoPro-level9.1-exp`, prop `ro.twrp.tokyopro.level=9.1-exp`.
- Script `scripts/level9.1-sync-stock-abi.sh`.
- Artefatos L5–L9 **preservados** (hashes em `logs/level9.1-prep-20261211/00-preserve-levels.txt`).

## 4. Compatibilidade das bibliotecas

| Componente | Compatível com TWRP ramdisk? | Nota |
|------------|------------------------------|------|
| Stock `libhidlmemory` + memory/allocator HIDL | Sim (live) | Linka contra `libhidlbase` TWRP; processos sobem |
| Stock VNDK-29 PureSoft + portable/messages | Sim (live) | Resolve símbolo `PureSoftKeymasterContextC1Ev` |
| Stock `libkeymaster4` + KM Trustonic bin | Sim (live) | Processo KM sobe; TA `teeKeyMaster4` carrega no dmesg |
| Substituir só KM soft TWRP | Intencional | Soft TWRP **não** serve para chaves Trustonic FBE |

## 5. Estado do SELinux

- Recovery: **Permissive**; init `u:r:init:s0`.
- Labels stock OEM **inválidos** na policy recovery se aplicados crus.
- `file_contexts` L9.1 → `system_file` nos bins relevantes.
- `ctl.start` ainda pode falhar sem type_transition `init`→domínio; **usar** `tokyopro.trustonic.start=1`.
- Não se desativa SELinux globalmente.

## 6. Estado do RPMB (somente leitura)

| Item | Resultado |
|------|-----------|
| `/dev/block/mmcblk0rpmb` | Presente |
| `/dev/rpmb0` | Presente |
| Escrita / provisionamento | **Não executado** |
| Erros runtime | `open session res 4` / ERROR -16 após KM; ERROR -1 res 8 em outro open |
| Impacto | Possível bloqueio de operações KM que dependem RPMB; TA carrega mesmo assim |

## 7. Estado do Keymaster

**Live overlay no L9-prep (sem flash), após push das libs stock:**

- Linker: **OK**
- Processo `keymaster@4.0-service.trustonic`: **running**
- dmesg: `teeKeyMaster4-package-4.0.2` / API 4 — **TA loaded**
- `keymaster_ver`: ainda `''` na sessão testada (TWRP ainda não re-inicializou crypto path)
- HAL “funcional para FBE”: **pendente** (RPMB + descoberta TWRP)

## 8. Estado do Gatekeeper

- Binário sobe (já no L9); utilidade para decrypt de volume **não comprovada**.
- Incluído no script opt-in L9.1.

## 9. Possibilidade de descriptografia FBE

| Critério | Estado |
|----------|--------|
| Userdata FBE stock | Confirmado (nomes cifrados em `/data/system`, `ro.crypto.state=encrypted`) |
| Bypass / format / wipe | **Não** |
| KM Trustonic link+TA | Avanço real vs L9 |
| `fscrypt` systemwide keys / mount plaintext | **Ainda não** na sessão prep |
| Expectativa L9.1 flash | Retestar decrypt **após** `tokyopro.trustonic.start=1` e sem format |

## 10. Pendências

1. Flash L9.1 **somente com autorização**.  
2. Smoke paridade L6/L9.  
3. `setprop tokyopro.trustonic.start 1` → validar HALs + `keymaster_ver`.  
4. Retest FBE sem wipe.  
5. Diagnóstico RPMB RO mais profundo (por que res 4 com TA up).  
6. MicroSD/OTG com mídia.  
7. Opcional: type_transition SELinux mínimo se quiser `ctl.start` nativo.

## Rollback (se flashar no futuro)

```bash
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA-256: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
# ou L6: builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
# SHA-256: 7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f
```

## Procedimento de teste (pós-autorização)

1. Pré-checks serial `EYDYTOAQAYLROBWO`, SHA L9.1, size 32 MiB, só `recovery`.  
2. `fastboot flash recovery` (LK, não fastbootd).  
3. `fastboot reboot recovery` → smoke UI/ADB/touch.  
4. `adb shell setprop tokyopro.trustonic.start 1`  
5. Verificar processos + dmesg TA Keymaster.  
6. Mount/Decrypt `/data` — **cancelar** se pedir format.  
7. Sem mídia: SD/OTG pendente.

## Diff resumido vs Level 9-prep

- + HIDL memory/allocator stock  
- + PureSoft/portable/messages ABI stock (vendor+system)  
- + `sepolicy/file_contexts`  
- + starter script / property  
- Version string `level9.1-exp`  
- Kernel/fstab/UI L6 **inalterados** por design  
