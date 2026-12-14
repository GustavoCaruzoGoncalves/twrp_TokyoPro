# Level 9.2 — descoberta HAL Keymaster no TWRP 3.7.1

## Como o TWRP obtém `keymaster_ver`

1. Em `Process_Fstab` (recovery): monta `/vendor` se possível  
2. `Process_Keymaster_Version` → `Get_Service_From_Manifest("/vendor", "android.hardware.keymaster")`  
3. Se vazio: desmonta vendor, lê prop `keymaster_ver`, tenta de novo no **ramdisk** `/vendor`  
4. `SetProperty("keymaster_ver", version)` — log: `Using keymaster version '…'`

Código: `bootable/recovery/twrp-functions.cpp`, `partitionmanager.cpp`.  
**Não** usamos `TW_FORCE_KEYMASTER_VER`.

## Resultado pós-flash L9.2 (`EYDYTOAQAYLROBWO`)

```
I:Keymaster_Ver::Unable to find vendor manifest on the device…
I:Keymaster_Ver::Using keymaster version '' for decryption
[keymaster_ver]: []
```

Dois passes (vendor + ramdisk) sem `Found version`. Fragmento e `manifest.xml` estavam no ramdisk.

### Causa

`find` encontra `android.hardware.keymaster@4.0.xml`, mas o path capturado por `Exec_Cmd` termina em `\n` → `Path_Exists` falso → parse nunca roda.

### Instância

Declaração VINTF: `@4.0::IKeymasterDevice/default` (igual stock).  
Runtime: processo KM sobe só após script manual; open session TEE **`res 4`** — sem prova de `registerAsService` / operação HAL.

## Stack Trustonic (manual)

Ordem do script: allocator → mobicore → tee → teeregistry → KM → GK — todos `OK` no log do starter.  
`on fs` / `setprop tokyopro.trustonic.start=1` **não** iniciaram a oneshot neste boot.

## Critérios

| # | Critério | Pós-flash |
|---|----------|-----------|
| 1 | VINTF reconhece KM 4.0 | ficheiros OK; **TWRP não aplica** |
| 2 | Instância HIDL registrada | **não comprovado** |
| 3 | Descoberta sem versão forçada | path correto; **bug impede** |
| 4 | Operação KM válida | **falha** (`res 4`) |
| 5 | fscrypt | **fail** (ver FBE) |

## Level 9.3

1. Trim newline após `find` (patch TWRP) **ou** só `manifest.xml` na imagem  
2. Start Trustonic early confiável  
3. Só então retestar operações KM / fscrypt
