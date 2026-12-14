# Level 9.5 — ABI and dependencies

## Hashes: recovery vs stock export

All central Trustonic binaries**coincide** with `artifacts/firmware stock search 2026121/trust export/windor`:

| Relativo | Estado |
|----------|--------|
| `bin/mcDriverDaemon` | present and compatible (MATCH) |
| `lib64/libMcClient.so` | present and compatible (MATCH) |
| `bin/hw/android.hardware.keymaster@4.0-service.trustonic` | present and compatible (MATCH) |
| `bin/hw/vendor.trustonic.tee@1.0-service` | present and compatible (MATCH) |
| `bin/hw/vendor.trustonic.teeregistry@1.0-service` | present and compatible (MATCH) |
| `bin/hw/android.hardware.gatekeeper@1.0-service` | present and compatible (MATCH) |
| `lib64/libkeymaster4.so` | presente (no ramdisk vendor) |

Log: `logs/level9.5-investigation/08-hash-stock-vs-recovery.txt`, `04-abi-needed.txt`.

## Table NEEDED (summary)

| Biblioteca | mcDriverDaemon | libMcClient | KM trustonic | tee@1.0 | teeregistry | gatekeeper |
|------------|:---:|:---:|:---:|:---:|:---:|:---:|
| liblog / libc / libm / libdl / libc++ | P | P | P | P | P | P |
| libMcClient.so | — | — | P | — | — | — |
| libkeymaster4.so | — | — | P | — | — | — |
| android.hardware.keymaster@4.0.so | — | — | P* | — | — | — |
| libhidlbase / libutils / … | — | — | P* | P* | P* | P* |
| vendor.trustonic.tee@1.0.so | — | — | — | P | — | — |

\* Solved in **runtime on device** under `/system/lib64` (confirmed by `find` + `/proc/<pid>/maps`). In the tree `recovery/root` host, several system libs do not appear as loose files (TWRP packaging); ** No** implies absence in installed img – processes carry them.

## Classification

| Item | Estado |
|------|--------|
| Trustonic vs Stock Binary | present and compatible |
| libMcClient ↔ daemon (mesma build stock) | present and compatible |
| HIDL KM 4.0 + libhidlbase no device | present; operational compatibility** unproven** (TEE session fails before) |
| Libs “ABSENT” only on host tree | not applicable / false positive inventory host |
| Incompatibilidade ABI como causa de res 32/4 | ** Discarded** with evidence of MATCH + MCP valid responses |

## ABI Conclusion

There is no evidence of missing symbols or mixing wrong blobs. The failure is of ** State/environment TEE** (persist/auth/sessions), not linker.
