# Level 9.4 — validação HAL Keymaster (limites)

## O que L9.3 já provou em device

- VINTF → `Found version 4.0` → `keymaster_ver=4.x` (sem forçar).  
- Script manual sobe allocator → mobicore → tee → registry → KM → GK.  
- Banner TA `teeKeyMaster4`; depois **`open session res 4`**.  
- `lshal` **ausente** no recovery.

## O que L9.4 prepara (sem flash)

- Import Trustonic no RC **realmente carregado** (`mt6762`) → auto-start deve registar o serviço.  
- Descoberta KM L9.3 intacta no binário recovery.  
- **Não** declara HAL funcional: falta evidência pós-flash de:
  1. `init.svc` / processos no boot sem script manual  
  2. registo HIDL (sem `lshal`: investigar `hwservicemanager` dump / cliente mínimo)  
  3. operação HAL não destrutiva com sucesso  
  4. sessão TEE ≠ `res 4`

## Ferramentas HIDL no recovery

| Ferramenta | Estado |
|------------|--------|
| `lshal` | não empacotada |
| `dumpsys hwservicemanager` | limitado / vazio em L9.3 |
| fd `/dev/hwbinder` no processo KM | observado (≠ registo comprovado) |

Não se inventa registo a partir do banner TA.

## RPMB / FBE

Separados. RO only / sem wipe. FBE só após HAL comprovada em runtime (próxima autorização de flash).
