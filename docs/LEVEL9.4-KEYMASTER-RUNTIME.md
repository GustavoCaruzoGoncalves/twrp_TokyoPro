# Level 9.4 — Keymaster em runtime

## Descoberta (natural) — **OK**

```
I:Found separate manifest for 'android.hardware.keymaster': …/android.hardware.keymaster@4.0.xml
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
[keymaster_ver]: [4.x]
```

No forced version.

## TA / open session

Auto boot and manual restore:

```
teeKeyMaster4-package-4.0.2-…
tlTeeKeymaster: Keymaster TA version 0400.0000
Limiting API version to 4
… mcp_cmd: open session: res 4
```

** Effective HAL operation: unproven** (`res 4`).

## Registro HIDL

'lshal' absent. Auto lawsuits died before the inspection. After manual restoration: KM process with `/dev/hwbinder`, but **without** proof of `registerAsService` / successful call.

## FBE

`fscrypt initiate systemwide keys` fail ×3 on boot. There's no progress on decrypt. Wipe.

## RPMB (RO)

`res 4` / `result(6)`; then `daemon not connected'. No writing.
