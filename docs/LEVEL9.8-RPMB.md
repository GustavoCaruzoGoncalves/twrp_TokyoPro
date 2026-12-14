# Level 9.8 — RPMB / Secure Storage (leitura)

## Stock

- Sem acesso shell a `/sys` RPMB / `mmc_rpmb` (permission denied).  
- Inference: Secure Storage Trustonic operating (KM TEE + stable daemon).
- **No** RPMB writing evidence at this stage (policy L9.8).

## TWRP L9.6

- Persist host RO; Store/authtok/backup not written by the host.
- SWd still tries to mount Secure FS (`partition 1`) — typically involves state in RPMB/TEE, not only host RO.

## Hypothesis

RO on host **not** prevents the attempt to mount SWd; it may fail if SWd expects Host RW metadata or RPMB synchronization that the stock completes with RW.
* *No** recreate TEE files or write RPMB.
