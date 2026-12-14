# Status TWRP — TokyoPro

**Atualizado:** 2026-12-11 (pós restore stock)  
**Política:** nenhum recovery será instalado sem autorização explícita.

## Estado atual do aparelho

- **Android stock `v4FBP-0` bootável** (restore seletivo concluído — `docs/STOCK-RESTORE-EXECUTION.md`).
- **Recovery instalado:** TWRP **Level 9-prep** (`5531b619…d65f`) — smoke OK; FBE decrypt ainda pendente.
- Rollback L6 disponível: `7f5be058…ee7f` (não necessário até o momento).
- Entrada recovery: Vol+ + Power ou `fastboot reboot recovery`.

## Avaliação: continuar TWRP ou focar Custom ROM?

O bring-up TWRP está **suficientemente maduro** como rede de segurança:

- L5 confirmado bootável.
- L6 experimental **instalado** e preservado após restore stock.
- L7/L8 compilados com caminho Trustonic seletivo.

**Recomendação:** manter L6 como recovery de emergência; L8 só com autorização de flash. Prioridade agora: **Custom ROM** sobre baseline stock validada.

## Níveis preservados

| Nível | Artefato | SHA-256 | Estado |
|-------|----------|---------|--------|
| **5** | `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img` | `358e80f1…2f18` | Confirmado, inicializável |
| **6** | `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img` | `7f5be058…ee7f` | Experimental, inicializável |
| **7** | `builds/experimental/twrp-TokyoPro-20261211-134124-level7-exp.img` | `578be3c5…41f2` | Compilado, **não** instalado |
| **8** | `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img` | `56f58bc9…34af` | Trustonic seletivo; serviços TEE disabled; **não** instalado |
| **9-prep** | `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img` | `5531b619…d65f` | **Instalado**; smoke OK |
| **9.1-exp** | `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` | `18c21881…f17d` | ABI/HIDL; **não** instalado |
| **9.2-exp** | `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img` | `6975c5cf…76d1` | VINTF KM; **não** instalado |

Nenhuma versão foi descartada. Rebuilds Mint vão para `builds/mint-repro/`.

## Level 8 (resumo)

- Trustonic stock v4FBP-0 seletivo no ramdisk.
- `mcDriverDaemon`, keymaster 4.0, gatekeeper, tee/teeregistry **disabled** por padrão.
- FBE flags de L6/L7 preservadas.
- Detalhes: `docs/LEVEL8-STATUS.md`.

## Build no Mint

- Device tree: `~/android/twrp_TokyoPro` → sync para `device/TCL/TokyoPro` na árvore `~/android/twrp-src`.
- Script: `scripts/build-recovery-mint.sh`.
- Manifest: `minimal-manifest-twrp` branch `twrp-12.1`.

## Finalização TWRP (2026-12-11)

- Estratégia L6 + Trustonic L8 → L9 **aprovada**
- **L9-prep instalado e validado (smoke):**  
  `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img` · SHA `5531b619…d65f`  
  Relatórios: `docs/LEVEL9-PREP-STATUS.md`, `docs/LEVEL9-HARDWARE-VALIDATION.md`
- Docs: roadmap, feature matrix, hardware tests, Trustonic integration

## Level 9.1 (experimental, **não** instalado)

- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img`  
- SHA-256: `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d`  
- Relatório: `docs/LEVEL9.1-STATUS.md` / `docs/LEVEL9.1-FINAL-VALIDATION.md`

## Level 9.2 (experimental, **não** instalado)

- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
- SHA-256: `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
- VINTF Keymaster 4.0 (descoberta real) + init `interface` + start `on fs`  
- Docs: `LEVEL9.2-STATUS.md`, `LEVEL9.2-VINTF-INTEGRATION.md`, `LEVEL9.2-KEYMASTER-DISCOVERY.md`, `LEVEL9.2-RPMB-DIAGNOSTIC.md`

## Próximos (TWRP)

1. Autorização para flash L9.2 (somente `recovery`).  
2. Confirmar `keymaster_ver` via VINTF + HAL; RPMB RO; fscrypt (sem wipe).  
3. MicroSD/OTG com mídia física.
