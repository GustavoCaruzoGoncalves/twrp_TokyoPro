# Level 9.5 — ABI e dependências

## Hashes: recovery vs stock export

Todos os binários Trustonic centrais **coincidem** com `artifacts/firmware_stock_search_20261211/trustonic_export/vendor`:

| Relativo | Estado |
|----------|--------|
| `bin/mcDriverDaemon` | presente e compatível (MATCH) |
| `lib64/libMcClient.so` | presente e compatível (MATCH) |
| `bin/hw/android.hardware.keymaster@4.0-service.trustonic` | presente e compatível (MATCH) |
| `bin/hw/vendor.trustonic.tee@1.0-service` | presente e compatível (MATCH) |
| `bin/hw/vendor.trustonic.teeregistry@1.0-service` | presente e compatível (MATCH) |
| `bin/hw/android.hardware.gatekeeper@1.0-service` | presente e compatível (MATCH) |
| `lib64/libkeymaster4.so` | presente (no ramdisk vendor) |

Log: `logs/level9.5-investigation/08-hash-stock-vs-recovery.txt`, `04-abi-needed.txt`.

## Tabela NEEDED (resumo)

| Biblioteca | mcDriverDaemon | libMcClient | KM trustonic | tee@1.0 | teeregistry | gatekeeper |
|------------|:---:|:---:|:---:|:---:|:---:|:---:|
| liblog / libc / libm / libdl / libc++ | P | P | P | P | P | P |
| libMcClient.so | — | — | P | — | — | — |
| libkeymaster4.so | — | — | P | — | — | — |
| android.hardware.keymaster@4.0.so | — | — | P* | — | — | — |
| libhidlbase / libutils / … | — | — | P* | P* | P* | P* |
| vendor.trustonic.tee@1.0.so | — | — | — | P | — | — |

\* Resolvidas em **runtime no device** sob `/system/lib64` (confirmado por `find` + `/proc/<pid>/maps`). No tree `recovery/root` host, várias libs de sistema não aparecem como ficheiros soltos (empacotamento TWRP); **não** implica ausência no img instalado — os processos carregam-nas.

## Classificação

| Item | Estado |
|------|--------|
| Binários Trustonic vs stock | presente e compatível |
| libMcClient ↔ daemon (mesma build stock) | presente e compatível |
| HIDL KM 4.0 + libhidlbase no device | presente; compatibilidade operacional **não comprovada** (sessão TEE falha antes) |
| Libs “ABSENT” só no host tree | não aplicável / falso positivo de inventário host |
| Incompatibilidade ABI como causa de res 32/4 | **descartada** com evidência de MATCH + MCP respostas válidas |

## Conclusão ABI

Não há evidência de símbolos em falta ou misturar blobs errados. A falha é de **estado/ambiente TEE** (persist/auth/sessões), não de linker.
