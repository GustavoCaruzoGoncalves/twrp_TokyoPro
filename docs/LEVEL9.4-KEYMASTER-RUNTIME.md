# Level 9.4 — Keymaster em runtime

## Descoberta (natural) — **OK**

```
I:Found separate manifest for 'android.hardware.keymaster': …/android.hardware.keymaster@4.0.xml
I:Found version in manifest: 4.0
I:Keymaster_Ver::Using keymaster version '4.x' for decryption
[keymaster_ver]: [4.x]
```

Sem forçar versão.

## TA / open session

Boot auto e restart manual:

```
teeKeyMaster4-package-4.0.2-…
tlTeeKeymaster: Keymaster TA version 0400.0000
Limiting API version to 4
… mcp_cmd: open session: res 4
```

**Operação HAL efetiva: não comprovada** (`res 4`).

## Registro HIDL

`lshal` ausente. Processos auto morreram antes da inspeção. Após restart manual: processo KM com `/dev/hwbinder`, mas **sem** prova de `registerAsService` / chamada bem-sucedida.

## FBE

`fscrypt_initialize_systemwide_keys` fail ×3 no boot (antes da stack estável). Não se avança decrypt. Sem wipe.

## RPMB (RO)

`res 4` / `result(6)`; depois `daemon not connected`. Sem escrita.
