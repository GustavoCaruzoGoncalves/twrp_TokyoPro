# Level 9.5 — Keymaster e HIDL

## What already works

- Descoberta VINTF: `keymaster_ver=4.x` via fragmento  
  `/vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml`  
  (recovery.log L9.4 / L9.5).
- Binary KM Trustonic = stock (hash MATCH).
- After manual restore: process
  `android.hardware.keymaster@4.0-service.trustonic` **vivo** (PID 632), com `libMcClient` / `libkeymaster4` / `android.hardware.keymaster@4.0.so` mapeados.

## O que falha

1. **Open session MCP res 4** immediately after banner `teeKeyMaster4` – TA gets to log in, but the NWd↔SWd session does not complete.
2. ** fscrypt initialize systemwide keys` failure ×3** — consistent with HAL without real cryptographic capability.
3. **Unproven HIDL record:**`lshal` and `proofs` missing in recovery; `service list` without keymaster/trustonic entries. Processes in `binder ioctl  write read` /sleep **Do not prove `registerAsService' successful before an FBE client.

## Ordem: TEE vs HIDL

| Etapa | Estado |
|-------|--------|
| Processo KM sobe | Yes (after rest) |
| TA banner no `tee_log` | Sim |
| Open session OK | ** No** (res 4) |
| Useful HAL for FBE | ** No** |
| hwservicemanager running | Sim (PID 322) |

The TEE dependency ** is not available in a usable way; discussing “complete” HIDL is premature until ‘open session’ returns 0.

## Init vs script

`init.recovery. trustonic.rc` declares `interface android.hardware.keymaster@4.0::IKeymasterDevice default` in `trustonic keymaster` service, but the boot uses the oneshot aggregator that delayes binary via shell. Stock torque **must**self-register; without HIDL tool in recovery, the record remains unverified**.

## SELinux

'getenforce'/force = **Permissive**. Observed stroke does not explain MCP failure (permissive=1). It's not the root cause.

## Recommendation

Before forcing versions or simulating answers: (1) keep mounted correctly; (2) Trustonic services like stable `service` init (non-oneshot aggregator); (3) minimum HIDL client or log `registerAsService` to prove manager.
