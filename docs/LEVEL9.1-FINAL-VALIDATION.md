# Level 9.1 — validação técnica final (pré-instalação)

**Data:** 2026-12-11 (~17:45 America/Sao_Paulo)  
**Escopo:** auditoria de artefato + evidências de overlay runtime + stock v4FBP-0 (RO)  
**Flash / wipe / format / RPMB write:** **não executados**  
**Recovery instalado no aparelho:** continua Level 9-prep (`5531b619…d65f`)  
**Logs:** `logs/level9.1-final-validation-20261211/` · overlay `logs/level9.1-prep-20261211/` · FBE L9 `logs/level9-flash-20261211/11-fbe-attempt.txt`

---

## Veredito (decisão de instalação)

**L9.1 corrige o bloqueio de linker/ABI do Trustonic e é superior ao L9-prep para bring-up TEE/KM.**  
**Ainda não desbloqueia FBE:** a primeira falha do fluxo TWRP é `keymaster_ver=''` por **ausência de VINTF Keymaster no ramdisk/vendor montado**, antes de qualquer operação criptográfica útil. Em paralelo, a sessão TEE/RPMB falha com `mcp_cmd … res 4` / ERROR -16 após o TA Keymaster carregar.

**Recomendação:**  
- **Não substituir L9-prep como recovery “final”** só para decrypt.  
- **Autorizar flash L9.1** apenas se o objetivo for validar HALs/opt-in no ramdisk oficial (smoke L6 + `tokyopro.trustonic.start`).  
- **Level 9.2** deve ser o candidato a substituir L9-prep para FBE (VINTF/`keymaster_ver` + retest RPMB).

---

## 1. Auditoria do artefato

| Check | Resultado |
|-------|-----------|
| Path | `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` |
| SHA-256 recalculado | `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d` |
| SHA esperado | **Match** |
| Tamanho | 33 554 432 (32 MiB) |
| Formato | Android bootimg, page 2048, cmdline MTK eng |
| Versão runtime (string) | `3.7.1_12-TokyoPro-level9.1-exp` |
| Prop | `ro.twrp.tokyopro.level=9.1-exp` |
| Kernel SHA-256 | `e0d40b7c…ad9f` — **idêntico** ao Level 9-prep |
| Ramdisk SHA | L9.1 `e0ba82e2…c4cf` ≠ L9 `04441da0…43aa` (esperado) |

### Levels 5–9 preservados

| Nível | SHA-256 |
|-------|---------|
| 5 | `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18` |
| 6 | `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f` |
| 7 | `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2` |
| 8 | `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` |
| 9-prep | `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f` |
| 9.1-exp | `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d` |

### Diff ramdisk vs Level 9-prep

**Adicionados (11):**  
`libhidlmemory.so`, `android.hidl.memory@1.0(.token)`, `android.hidl.allocator@1.0`, `hw/android.hidl.memory@1.0-impl`, `libhidlallocatorutils`, `android.hidl.allocator@1.0-service`, `tokyopro_trustonic_start.sh`, `vendor/lib64/{libpuresoftkeymasterdevice,libkeymaster_portable,libkeymaster_messages}.so`

**Removidos:** nenhum  

**Alterados (relevantes):** `init.recovery.trustonic.rc`, `file_contexts.bin` / `vendor_file_contexts`, `prop.default`, `system/lib64` PureSoft/portable/messages (ABI stock), `recovery`/`twrp` (version string)

### HIDL

Todos presentes no ramdisk L9.1; NEEDED resolvem contra libs TWRP existentes (`libhidlbase`, `libhidltransport`, `libhwbinder`). SHA `libhidlmemory` = stock `c9f10a8a…3097`.

### Keymaster ABI

| Lib | Símbolo crítico | Estado |
|-----|-----------------|--------|
| `vendor/lib64/libkeymaster4.so` (stock) | **U** `PureSoftKeymasterContextC1Ev` | Inalterado vs L9 |
| L9 `system/.../libpuresoft…` | Só ctor `(KmVersion, level)` | **Incompatível** |
| L9.1 `…/libpuresoft…` (VNDK-29) | **T** `PureSoftKeymasterContextC1Ev` | **Compatível** |
| L9.1 `libkeymaster_portable` | **T** `AndroidKeymaster(Context*, ulong)` | **Compatível** |

### Init / permissões / SELinux

- Serviços Trustonic + `hidl_memory_l91` + starter: **disabled**, `seclabel u:r:recovery:s0`
- Opt-in: `setprop tokyopro.trustonic.start 1` → `tokyopro_trustonic_start.sh`
- Bins modo `755`
- `file_contexts` no image: paths Trustonic → `u:object_r:system_file:s0` (não `rootfs`; tipos OEM `mobicore_exec` evitados)
- `ctl.start` ainda pode falhar sem type_transition — script é o caminho suportado

### Lacuna VINTF (crítica para TWRP decrypt)

Ramdisk L9.1 `vendor/etc/vintf/manifest/` contém **apenas** `android.hardware.health@2.1.xml`.  
**Não** há fragmento/`manifest.xml` com `android.hardware.keymaster@4.0`.

Stock `v4FBP-0` declara explicitamente:

```xml
<hal format="hidl">
  <name>android.hardware.keymaster</name>
  <transport>hwbinder</transport>
  <version>4.0</version>
  <interface><name>IKeymasterDevice</name><instance>default</instance></interface>
  <fqname>@4.0::IKeymasterDevice/default</fqname>
</hal>
```

(também gatekeeper 1.0, `vendor.trustonic.tee` / `teeregistry`)

---

## 2. Validação Trustonic (overlay runtime + stock)

Fonte: overlay libs L9.1 sobre ramdisk L9-prep (`logs/level9.1-prep-20261211/`), **sem** serviços duplicados além da sequência única; stock Android para referência de interfaces.

| Serviço | Processo | Linker | Evidência além de PID | Estado |
|---------|----------|--------|------------------------|--------|
| Allocator (`android.hidl.allocator@1.0`) | Sobe | OK | `binder_ioctl`; stock: `init.svc.hidl_memory=running`, `lshal` `IAllocator/ashmem` | **Funcional p/ dependência HIDL** (recovery: registro hwservice não auditado com `lshal` — binário ausente) |
| Mobicore | Sobe | OK | TAs no dmesg; futex wait | **Parcial / OK daemon** |
| Trustonic TEE | Sobe | OK (após hidlmemory) | `binder_ioctl`; stock `ITee/default` | **Processo OK; HAL recovery não confirmado via lshal** |
| TEE Registry | Sobe | OK | idem; stock `ITeeRegistry/default` | **Processo OK; HAL recovery não confirmado** |
| Keymaster Trustonic | Sobe | OK (após ABI) | dmesg **`teeKeyMaster4-package-4.0.2`**, API 4; em seguida **RPMB res 4**; stock `IKeymasterDevice/default` + processo KM | **TA load OK; operação TEE/RPMB falha; TWRP não consome HAL (`keymaster_ver` vazio)** |
| Gatekeeper | Sobe | OK | `binder_ioctl`; stock `IGatekeeper/default` + `gatekeeperd` | **Processo OK; papel no FBE volume não comprovado** |

**Conclusão Trustonic:** integração **de empacotamento/link/TA** está funcional no L9.1. Integração **ponta a ponta com TWRP crypto + RPMB** **não**.

---

## 3. Diagnóstico FBE — primeira falha

Fluxo TWRP (`partitionmanager.cpp` → `Process_Keymaster_Version`):

1. Lê versão de `android.hardware.keymaster` via **VINTF em `/vendor`**  
2. Se vazio → prop `keymaster_ver`  
3. Se vazio → tenta manifest do **ramdisk**  
4. Log: `Using keymaster version '' for decryption`  
5. `fscrypt_initialize_systemwide_keys returned fail` (×3)  
6. UI decrypt; `ro.crypto.state=encrypted`; nomes FBE cifrados em `/data/system`

Evidência L9 (`11-fbe-attempt.txt`):

```
I:Separate manifest doesn't exist for 'android.hardware.keymaster'
I:Keymaster_Ver::Unable to find vendor manifest on the device, and no default value set. Checking the ramdisk manifest
I:Keymaster_Ver::Using keymaster version '' for decryption
fscrypt_initialize_systemwide_keys returned fail
```

**Primeira operação que falha (causa raiz no caminho TWRP):**  
descoberta da versão Keymaster / seleção do serviço (`keymaster_ver` permanece vazio) por **manifest VINTF ausente** no vendor do recovery e no ramdisk — **não** é ainda a chamada fscrypt em si.

**Bloqueio seguinte (mesmo com HAL up via overlay):**  
após load do TA Keymaster, `mcp_cmd: open session: res 4` / ERROR -16 (RPMB/TEE session) — impede operações KM que dependem de sessão segura.

**Não** houve bypass, format, wipe ou regeneração de chaves.

Userdata: FS f2fs pode montar “busy/mounted”, mas conteúdo de usuário permanece **cifrado** (listagens com nomes FBE).

---

## 4. Diagnóstico RPMB (somente leitura)

| Item | Achado |
|------|--------|
| Nós | `/dev/block/mmcblk0rpmb`, `/dev/rpmb0` (recovery e stock) |
| Stock labels | `rpmb_block_device` / `teei_rpmb_device` |
| Escrita / provisionamento | **Não realizado** |
| Sintoma | `Trustonic TEE: ERROR -16 mcp_cmd: open session: res 4` |
| Contexto kernel | thread `rpmb_open`; `rpmb_gp_open_session … mc_open_session failed, result(6)` |
| Timing | Também ocorre **antes** do daemon (espera “daemon not connected”); **depois** do KM TA load (res 4 no processo keymaster) |
| Interpretação | Sessão MobiCore/RPMB **não** estabelece corretamente no recovery; distinto do Android stock onde KM HAL está up (`lshal` + processo Trustonic) |

Hipóteses para L9.2 (RO): timing daemon vs `rpmb_open`, permissões/contexto de `/dev/rpmb0`, paths `mcRegistry`/`persist`, diferença de policy — **sem** escrita em RPMB.

---

## 5. Diferenças vs Level 9-prep

| Aspecto | L9-prep | L9.1-exp |
|---------|---------|----------|
| Kernel | prebuilt `e0d40b7c…` | **igual** |
| HIDL memory/allocator | ausente → tee/teeregistry não linkam | **presente** |
| PureSoft / portable ABI | TWRP soft (ctor novo) | **stock VNDK-29** |
| KM Trustonic | não linka | linka; TA carrega (overlay) |
| Start Trustonic | `ctl.start` frágil | + `tokyopro.trustonic.start` |
| VINTF keymaster | ausente | **ainda ausente** |
| `keymaster_ver` / FBE | falha | **ainda falha** (mesma 1ª causa) |
| RPMB res 4 | sim | sim (evidência overlay) |
| Paridade UI L6 | mantida | esperada (sem mudança fstab/UI) |

---

## 6. Pendências Level 9.2

1. **VINTF mínimo** no ramdisk: fragmento `android.hardware.keymaster@4.0` (+ gatekeeper/trustonic se necessário) **ou** `keymaster_ver=4.0` / `TW_FORCE_KEYMASTER_VER` alinhado ao stock.  
2. Garantir que TWRP **inicie** o serviço KM Trustonic **antes** de `fscrypt_initialize_systemwide_keys` (ordem boot vs opt-in).  
3. Confirmar registro hwservice (`IKeymasterDevice/default`) no recovery (trazer `lshal` ou probe Binder).  
4. Diagnóstico RPMB RO (`res 4` / result 6) vs stock.  
5. Retest FBE **sem wipe** após 1–4.  
6. MicroSD/OTG com mídia.  
7. SELinux: type_transition opcional se quiser `ctl.start` nativo.

---

## 7. Procedimento se autorizado a flashear L9.1 (não executado)

```bash
# Pré-checks + somente recovery, LK fastboot:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img
# Rollback:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA L9: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
```

Pós-boot: smoke L6 → `setprop tokyopro.trustonic.start 1` → inspecionar `keymaster_ver` / recovery.log / dmesg RPMB → Mount Data **sem** aceitar format.

---

## Resumo executivo

| Pergunta | Resposta |
|----------|----------|
| Artefato íntegro? | **Sim** (SHA/tamanho/versão/kernel) |
| Trustonic “funcional”? | **Parcial:** link+daemon+TA sim; HAL consumido pelo TWRP + RPMB **não** |
| FBE desbloqueado? | **Não** — 1ª falha: VINTF/`keymaster_ver=''` → fscrypt keys fail |
| Substituir L9-prep agora? | **Só para testes HAL**; **não** como base decrypt. Preferir **L9.2** para substituição definitiva |
