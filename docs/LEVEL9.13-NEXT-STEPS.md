# Level 9.13 — Next steps (proposal L9.14 — without implementation here)

## Fechado

- L9.12 flash + readback + boot
- Gate SFS4 diag funciona em hardware  
- Trustonic advances up to mount/format SPS and **HALTED** under RO

## Proposal L9.14 (explicit auth requires)

1. Persist Controlled Test ** Temporary RW** only for bootstrap TEE, with:
   - criteria PASS/FAIL;
   - acceptance of possible rewrite of the Store;
   - observation if “Formatting partition 1” completes and if HALTED disappears;
   - **sem** restore manual do Store 18432.  
2. Em paralelo (sem RW): alinhar `-r` ao stock e retestar sob RO.  
3. Do not declare KM ready without HIDL/non-destructive consultation.

## Status to maintain until auth

Recovery **L9.12** · persist RO default · no extra flash · no code changed at this level.
