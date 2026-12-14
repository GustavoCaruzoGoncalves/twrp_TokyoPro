# Investigação Trustonic / FBE — TECTOY ON (TokyoPro)

**Data:** 2026-12-11  
**Complementa:** `trustonic-fbe-research.md`, `vendor-recovery-investigation.md`, `userdata-filesystem-diagnosis.md`

## 1. Cadeia esperada de descriptografia FBE

1. Kernel expõe `/dev/mobicore`, `/dev/mobicore-user`, `/dev/rpmb0`
2. `mcDriverDaemon` + `mcRegistry` (TAs `.drbin`)
3. `vendor.trustonic.tee` / `teeregistry` (HIDL)
4. Keymaster Trustonic (`3.0` e/ou `4.0-service.trustonic`)
5. Gatekeeper Trustonic
6. keystore / vold / fscrypt policy v2
7. Metadata decrypt (`/metadata` = `md_udc`) + mount F2FS `/data`

## 2. O que o hardware ainda expõe (Level 6 runtime)

```
/dev/mobicore
/dev/mobicore-user
/dev/rpmb0
```

**Não** presentes: `/dev/teei_*`, `/dev/ut_keymaster`, `/dev/tee0` (stack Microtrust/BeanPod).

O arquivo `recovery/root/init.recovery.microtrust.rc` herdado do tree genérico MTK **não corresponde** aos nós deste aparelho. O TEE real é **Trustonic MobiCore** (DTB/stock strings + devices).

Props observados em campanhas anteriores: `ro.crypto.type=file`, filenames `aes-256-cts:v2`, contents `aes-256-xts`; `keymaster_ver` vazio.

## 3. O que o vendor remanescente prova

No dump `vendor_mapper.img` (FS quebrado, dados a partir de ~64 MiB):

| Componente | Evidência |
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

Versão ClientLib **410** sugere stack Trustonic alinhada a Android 10 MTK (compatível com ODM `sdk=29`).

## 4. Por que a TWRP ainda não descriptografa

| Etapa | Status |
|---|---|
| Identificar FBE flags | OK (Level 6) |
| Montar `/metadata` (`md_udc`) | OK fisicamente; **conteúdo só `lost+found`** |
| Montar F2FS userdata | Falha — ver diagnóstico userdata (partição aparenta zerada) |
| Iniciar Trustonic userspace | **Falta** — vendor não monta; blobs não estão no ramdisk |
| Keymaster HAL | **Ausente** → `keymaster_ver` vazio |
| Obter chaves FBE | **Bloqueado** sem keymaster/TEE userspace + material em metadata/RPMB |

Duas barreiras independentes:

1. **Stack Trustonic incompleta na recovery** (recuperável com vendor stock / blobs certos).
2. **Userdata sem superbloco F2FS / amostras = zeros** (não é “só falta decrypt” — ver doc userdata).

## 5. Hipótese: corrupção do Android original

| Efeito | Ligação com FBE |
|---|---|
| `system` = GSI A13 | Remove framework stock; não remove TEE kernel, mas remove dependências Android |
| `vendor` FS destruído | Remove `mcDriverDaemon`, keymaster, mcRegistry do boot path |
| `/metadata` vazio | Sem key directories vold/FBE metadata |
| `userdata` zerada (amostras) | Sem filesystem para descriptografar |

A corrupção/substituição do Android **explica** a ausência de Keymaster/Trustonic userspace e a falha de decrypt **mesmo com TWRP FBE flags corretas**.  
Separadamente: mesmo restaurando Trustonic, **não há evidência atual de userdata criptografada intacta**.

## 6. O que NÃO fazer

- Soft keymaster / bypass de criptografia
- Format/wipe userdata “para testar”
- Assumir que Microtrust (`teei_daemon`) é o TEE deste aparelho
- Flashar vendor de outro modelo sem validar Trustonic 410 + SKU

## 7. O que falta para testar decrypt de forma legítima

1. `vendor.img` stock válido (firmware 5029Y `QP1A.190711.020` / TECTOY `v4FBP-0` preferencial).
2. Empacotar no ramdisk TWRP: daemon, libs, `mcRegistry`, HALs, `trustonic.rc`.
3. Confirmar `keymaster_ver` ≠ vazio e comunicação com `/dev/mobicore*`.
4. Só então tentar decrypt — **se** userdata voltar a apresentar F2FS válido (hoje não apresenta nas amostras).

**Nota crítica:** recuperar serviços ≠ recuperar chaves de dados antigos se metadata/RPMB/userdata foram apagados.
