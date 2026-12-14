# Level 9.11 — mcRegistry (static analysis)

**Binary:**‘artifacts/firmware stock search 2026121/trust export/vendor/bin/mcDriverDaemon’
**SHA-256:** `cbe99b0e058d998e77356f90b3fc0bdbc68ac3195929d406df863afac21affe6`  
**vs TWRP tree:** **MATCH** (`recovery/root/vendor/bin/mcDriverDaemon`)

Levels of evidence: **(1)** strings · **** static reference · **(3)** known execution path · **(4)** runtime observed.

## Processo / paths

| Item | Evidence | Level |
|------|-----------|-------|
| Processo | `mcDriverDaemon` service `mobicore` | 3/4 |
| Safe partition | `--P1 /mnt/vendor/persist/mcRegistry` → `Store_%1X.tf` | 1+3 |
| Auth | `00000000.authtokcont`, `mcRegistryReadAuthToken`, backup `.backup` | 1 |
| Paths alt. | `/vendor/app/mcRegistry`, `/system/app/mcRegistry`, `/data/vendor/mcRegistry` | 1 |
| Secure World | `Initialise Secure World`, `SecureWorld.cpp` (GUD 410) | 1 |

## Reading / writing (strings)

| Operation | Strings | Level |
|----------|---------|-------|
| Read auth | `Found AuthToken`, `Failed to read AuthToken…backup` | 1 |
| Store So.* | `mcRegistry store So.Root/Soc/Sp/TrustletCont/Data` | 1 |
| I/O | `fopen`, `fwrite`, `ftruncate`, `rename`, `unlink` | 1 |
| Mensagem path | `Specific partition path used for Store_%1X.tf, stored in %s` | 1 |

* *Runtime Stock (L9.8):**Trustonic+KM4 OK with persist RW → store path**probably** exercised (**inferred**, not stroke) — level **4 partial**.

**Runtime TWRP L9.6:** SWd `Mounting partition 1` → MCP timeout → TEE HALTED (**observed** in L9.6/9.7 logs — level **4**, without proof of which 'fwrite' failed.

## Formato Store

Host file post-stock begins with **`SFS4`**. Daemon reference partitions 0–15 and `Store %1X.tf`.
Update: presence of 'ftruncate' + 'fwrite' + 'rename' favors ** atomic/rewrite-rewrite**, not only append — **level 1**, does not prove the event 18432→4096.

## Drivers `-r`

Stock `trustonic.rc`: lista longa (incl. 0514, 020b, 030c, 0706, widevine, 0609, 9073…).  
TWRP `init.recovery.trustonic.rc`: subconjunto + 0715/0717.  
`-r` = “secure driver to load at start-up” — **not** is the path of the Store file; it can affect SWd after mount.

## What **not** was observed

- Chamada concreta que encolheu 18432→4096  
- Use of temporary file in event
- SFS version migration documented in binary beyond magical host
- Writing caused at this stage (forbidden)
