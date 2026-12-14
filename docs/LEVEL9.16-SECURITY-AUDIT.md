# Level 9.16 — Safety audit (image 9.15.3)

Audit**static** of the tree + runtime of cycles. **No*Trustonic behavior change.

| Check | Result |
|-------|-----------|
| Persist RW antes do Trustonic | **PASS** (controller) |
| Sem trigger `persist.ready→start` | **PASS** |
| `--P1` presente | **PASS** |
| Minimum `-r` (020f+0512) | **PASS** |
| TEE services 'disabled' to controller | **PASS** |
| Vendor stock RC `*.stock-disabled` | **PASS** |
| No RPMB manual writing / mcRegistry store in scripts | **PASS** |
| Recurrent STH2 format in boot | **FAIL** (inesperado) |
| keystore2 crash-loop (framework) | **WARN** (not Trustonic) |
| SELinux | permissive recovery; avc entrypoint KM (does not block) |

No correction of code in this step (priority validate 9.15.3).
