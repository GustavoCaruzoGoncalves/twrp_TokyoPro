# TRUSTONIC-COMPATIBILITY — 9.18.x

- Sem alterações a Mobicore / Keymaster / Gatekeeper / TEE blobs.
- Persist permanece RO na política.
- RPMB / Store_1.tf: sem acesso de escrita.
- FBE unlock: **NOT SUPPORTED** (inalterado desde 9.18.0).
- Conclusão 9.17.13 HW: TEE HALTED=0, PIN após rollback PASS — preservada como baseline.
- GSI 17: risco alto se system novo falar com Trustonic vendor 10 — **não testar** sem autorização.
