# TRUSTONIC-COMPATIBILITY — 9.18.x

- No changes to Mobiare / Keymaster / Gatekeeper / TEE blobs.
- Persist remains RO in politics.
- RPMB / Store 1.tf: no writing access.
- FBE unlock: **NOT SUPPORTED** (inalterado desde 9.18.0).
- Conclusion 9:17.13 HW: TEE HALTED=0.PIN after rollback PASS — preserved as baseline.
- GSI 17: High risk if new system talk to Trustonic vendor 10 — **don't test** without authorization.
