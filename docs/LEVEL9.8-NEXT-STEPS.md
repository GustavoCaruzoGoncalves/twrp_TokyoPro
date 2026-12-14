# Level 9.8 — Next steps (without flash at this stage)

## Fechado no L9.8 (stock only)

- Trustonic inventory runtime stock.
- Persist RW vs RO documentado.  
- Diff init / `-r` / MATCH binaries.
- Root cause: SWd Secure FS mount + ambiente TWRP (RO + bootstrap).

## Pending (explicit authorisation required)

1. **Hash Store RO**after stock boot — flash TWRP L9.6 recovery-only + mount RO, without writing.
2. **L9.9 candidates** (only with auth):
   - try mount persist ** Temporary RW** only for bootstrap TEE (risk: write persist);
   - alinhar `-r` ao stock;  
   - alinhar ordem `start`/KM ao stock;  
   - ** No** RPMB write / wipe / manufacture TEE files.

## Policy

Recovery-only when authorized; persist RO default; no wipe/RPMB write; no git push.
