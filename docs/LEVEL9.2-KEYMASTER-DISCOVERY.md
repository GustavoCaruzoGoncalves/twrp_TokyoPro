# Level 9.2 — descoberta HAL Keymaster no TWRP 3.7.1

## How TWRP gets `keymaster ver`

1. In `Process Fstab` (recovery): mount `/vendor` if possible
2. `Process_Keymaster_Version` → `Get_Service_From_Manifest("/vendor", "android.hardware.keymaster")`  
3. If empty: dismount vendor, read prop `keymaster ver`, try again in **ramdisk** `/windor`
4. `SetProperty("keymaster_ver", version)` — log: `Using keymaster version '…'`

Code: `bootable/recovery/twrp-functions.cpp`, `partitionmanager. cpp`.
** No** we use `TW FORCE KEYMASTER VER'.

## Post-flash result L9.2 (`EYDYTOAQAYLROBWO`)

```
I:Keymaster_Ver::Unable to find vendor manifest on the device…
I:Keymaster_Ver::Using keymaster version '' for decryption
[keymaster_ver]: []
```

Dois passes (vendor + ramdisk) sem `Found version`. Fragmento e `manifest.xml` estavam no ramdisk.

### Causa

`find` encontra `android.hardware.keymaster@4.0.xml`, mas o path capturado por `Exec_Cmd` termina em `\n` → `Path_Exists` falso → parse nunca roda.

### Order

Declaration VINTF: `@4.0::IKeymasterDevice/default` (equal stock).
Runtime: KM process goes up only after manual script; open session TEE **`res 4`** — without proof of `registerAsService` / operation HAL.

## Stack Trustonic (manual)

Ordem do script: allocator → mobicore → tee → teeregistry → KM → GK — todos `OK` no log do starter.  
`on fs` / `setprop tokyopro. Trustonic.start=1` They started oneshot on this boot.

## Criteria

| # | Criteria | Post-flash |
|---|----------|-----------|
| 1 | VINTF reconhece KM 4.0 | OK files; **TWRP does not apply** |
| 2 | Registered HIDL instance | ** Unproven** |
| 3 | Discovery without forced version | path correto; **bug impede** |
| 4 | Operation valid KM | **falha** (`res 4`) |
| 5 | fscrypt | **fail** (ver FBE) |

## Level 9.3

1. Trim newline after 'find' (TWRP patch) ** only `manifest.xml' in the image
2. Start Trustonic early reliable
3. Only then retest KM / fscrypt operations
