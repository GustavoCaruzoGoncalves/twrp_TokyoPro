# TWRP Level 8 experimental — status

**Imagem:** `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img`  
**SHA-256:** `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af`  
**Tamanho:** 33 554 432 (32 MiB)  
**Versão:** `TokyoPro-level8-exp`  
**Flash:** **NÃO autorizado / NÃO executado**

## Objetivos

Integrar Trustonic **stock** `v4FBP-0` de forma seletiva no ramdisk, sem substituir Level 5/6/7 e sem auto-start agressivo.

## O que entrou (seletivo)

Origem: `artifacts/firmware_stock_search_20261211/trustonic_export/vendor/` → `recovery/root/vendor/`

| Componente | Status |
|---|---|
| `mcDriverDaemon` | Empacotado; serviço `mobicore` **disabled** |
| Keymaster 4.0 `.trustonic` | Empacotado; serviço **disabled** |
| Gatekeeper 1.0 | Empacotado; serviço **disabled** |
| `vendor.trustonic.tee@1.0` / teeregistry | Empacotados; **disabled** |
| `libMcClient.so`, `libTEECommon.so`, `kmsetkey.trustonic.so`, `libMcGatekeeper.so` | Empacotados (arm64) |
| `libkeymaster4*.so`, gatekeeper hw impls | Empacotados |
| `app/mcRegistry/` | 24 arquivos presentes no vendor stock |
| `init.recovery.trustonic.rc` | Importado por `init.recovery.mt6765.rc` |
| Stock `vendor/etc/init/*.rc` | Renomeados `*.stock-disabled` (evita auto-start `class core`) |
| Props | `ro.hardware.kmsetkey=trustonic`, `ro.vendor.mtk_trustonic_tee_support=1` |
| ueventd mobicore | Já presente (`ueventd.mt6765.rc`) |
| FBE flags Level 6/7 | Preservadas |
| `tokyopro_diag.sh` | Preservado |

## Análise ELF (aarch64)

| Binário | Arch | NEEDED relevantes |
|---|---|---|
| mcDriverDaemon | ELF64 AArch64 | liblog, libc++, libc — **mínimo** (bom para recovery) |
| keymaster@4.0-service.trustonic | ELF64 | libMcClient, libkeymaster4, HIDL keymaster@4.0, libcrypto, libhidlbase… |
| gatekeeper@1.0-service | ELF64 | gatekeeper@1.0 HIDL, libhardware, libhidl* |
| tee / teeregistry services | ELF64 | vendor.trustonic.*.so, libbinder, hidl memory |

HIDL frameworks (`android.hardware.keymaster@4.0.so`, etc.) **não** estão no vendor stock export; espera-se que venham do system do ramdisk TWRP. Validação runtime pendente (após flash autorizado).

## Limitações / TAs ausentes

O `trustonic.rc` OEM lista TAs que **não existem** neste `vendor.img` stock:

`020b`, `030c`, `0514`, `0609`, `0706…7169`, widevine `4018…`, `9073…`, etc.

Level 8 carrega apenas TAs **presentes**. Impacto: features DRM/fp/spi extras podem faltar; keymaster/sec pode depender de TAs presentes (`0512` sec, `020f` utils) — **a confirmar em runtime**.

## O que NÃO faz Level 8 sozinho

- Não restaura vendor na super do aparelho.
- Não garante decrypt de userdata (userdata sem F2FS válido nas amostras).
- Não substitui necessidade de hwservicemanager/keystore completos para FBE.
- Microtrust (`teei_daemon`) continua **ausente** (correto para este HW).

## Validação feita

- Build WSL OK (~1m49s).
- `mcDriverDaemon` presente no ramdisk de saída.
- Hash gerado; Level 5/6/7 revalidados intactos.

## Validação pendente (requer autorização de flash)

1. Flash **somente** `recovery` (não recovery2) com Level 8.  
2. Boot Vol+; ADB; `sh /system/bin/tokyopro_diag.sh`.  
3. `setprop ctl.start mobicore` → logs `/dev/mobicore*`.  
4. Tentativa controlada keymaster (se hwservicemanager up).  
5. Restore imediato para Level 6/5 se regressão.

## Riscos de instalar Level 8

- Baixo para brick (só recovery; recovery2 intacto).  
- Médio para regressão UI/crypto se libs conflitarem.  
- Restore: Level 6 ou Level 5 milestone.
