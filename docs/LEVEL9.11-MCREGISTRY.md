# Level 9.11 — mcRegistry (análise estática)

**Binário:** `artifacts/firmware_stock_search_20261211/trustonic_export/vendor/bin/mcDriverDaemon`  
**SHA-256:** `cbe99b0e058d998e77356f90b3fc0bdbc68ac3195929d406df863afac21affe6`  
**vs TWRP tree:** **MATCH** (`recovery/root/vendor/bin/mcDriverDaemon`)

Níveis de evidência: **(1)** strings · **(2)** referência estática · **(3)** caminho de execução conhecido · **(4)** runtime observado.

## Processo / paths

| Item | Evidência | Nível |
|------|-----------|-------|
| Processo | `mcDriverDaemon` service `mobicore` | 3/4 |
| Partição segura | `--P1 /mnt/vendor/persist/mcRegistry` → `Store_%1X.tf` | 1+3 |
| Auth | `00000000.authtokcont`, `mcRegistryReadAuthToken`, backup `.backup` | 1 |
| Paths alt. | `/vendor/app/mcRegistry`, `/system/app/mcRegistry`, `/data/vendor/mcRegistry` | 1 |
| Secure World | `Initialise Secure World`, `SecureWorld.cpp` (GUD 410) | 1 |

## Leitura / escrita (strings)

| Operação | Strings | Nível |
|----------|---------|-------|
| Read auth | `Found AuthToken`, `Failed to read AuthToken…backup` | 1 |
| Store So.* | `mcRegistry store So.Root/Soc/Sp/TrustletCont/Data` | 1 |
| I/O | `fopen`, `fwrite`, `ftruncate`, `rename`, `unlink` | 1 |
| Mensagem path | `Specific partition path used for Store_%1X.tf, stored in %s` | 1 |

**Runtime stock (L9.8):** Trustonic+KM4 OK com persist RW → store path **provavelmente** exercitado (**inferido**, não strace) — nível **4 parcial**.

**Runtime TWRP L9.6:** SWd `Mounting partition 1` → MCP timeout → TEE HALTED (**observado** em logs L9.6/9.7) — nível **4**, sem prova de qual `fwrite` falhou.

## Formato Store

Host file pós-stock começa com **`SFS4`**. Daemon referencia partições 0–15 e `Store_%1X.tf`.  
Atualização: presença de `ftruncate` + `fwrite` + `rename` favorece **rewrite atómico/resize**, não só append — **nível 1**, não prova do evento 18432→4096.

## Drivers `-r`

Stock `trustonic.rc`: lista longa (incl. 0514, 020b, 030c, 0706, widevine, 0609, 9073…).  
TWRP `init.recovery.trustonic.rc`: subconjunto + 0715/0717.  
`-r` = “secure driver to load at start-up” — **não** é o path do ficheiro Store; pode afetar SWd após mount.

## O que **não** foi observado

- Chamada concreta que encolheu 18432→4096  
- Uso de ficheiro temporário no evento  
- Migração de versão SFS documentada no binário além do magic host  
- Escrita provocada nesta etapa (proibida)
