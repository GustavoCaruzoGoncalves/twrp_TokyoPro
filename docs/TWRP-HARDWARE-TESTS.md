# Plano e registro de testes de hardware — TWRP TokyoPro

**Atualizado:** 2026-12-11  
**Aparelho:** EYDYTOAQAYLROBWO · TECTOY_5029Y · TokyoPro  
**Recovery instalada:** Level 6 (não substituir sem autorização)  
**Política:** testes não destrutivos por padrão; sem wipe/format/flash sem ordem explícita  

## Ambientes de teste

| Ambiente | Uso |
|----------|-----|
| A — TWRP L6 atual | Smoke e storage RO, USB, diag |
| B — Android stock `v4FBP-0` | Referência crypto/TEE/drivers |
| C — Nova recovery (L8/L9) | Só após autorização de flash + plano de rollback |

## Procedimentos sem alterar partições (Ambiente A)

### A1. Boot e UI
1. Vol+ + Power → TWRP.
2. Confirmar `getprop ro.twrp.version`, serial, model.
3. Navegar menus; ajustar brilho.
4. Registrar: OK / falha + `logs/twrp-hw-YYYYMMDD/`.

**Status atual:** Confirmado em L5/L6 (histórico).

### A2. Bloco e lógicas (RO)
```bash
adb shell ls -l /dev/block/by-name /dev/block/mapper
adb shell mount -t ext4 -o ro /dev/block/mapper/system /tmp/sys
# repetir vendor/product/odm; umount
```
**Status atual:** Confirmado pós-restore stock.

### A3. Metadata / cache / data (sem format)
```bash
adb shell mount -t ext4 -o ro /dev/block/by-name/md_udc /tmp/meta
adb shell mount -t f2fs -o ro /dev/block/by-name/userdata /tmp/data   # pode falhar se FBE
```
**Status atual:** md_udc OK; userdata FBE → expect fail até decrypt.

### A4. USB ADB
```bash
adb devices -l
adb shell echo ok
adb push /tmp/tiny /tmp/tiny && adb pull /tmp/tiny
```
**Status atual:** Confirmado.

### A5. MicroSD (requer cartão)
Paths: `/devices/platform/externdevice/mmc_host/mmc1`

1. Inserir cartão (FAT/exFAT/ext4 conhecido).
2. `ls /dev/block/mmcblk1*`; `cat /proc/partitions`.
3. Mount RO → listar → umount → remover → confirmar ausência.
4. **Não** formatar o cartão do usuário nos testes iniciais.

**Status atual:** Não testado (sem mídia). Host sysfs Confirmado.

### A6. OTG (requer pendrive)
Paths: `/devices/platform/mt_usb/musb-hdrc/usb1`

1. Conectar OTG + pendrive.
2. `ls /dev/block/sd*`; dmesg tail.
3. Mount RO → ler arquivo → umount.

**Status atual:** Não testado (sem mídia). Host sysfs Confirmado.

### A7. MTP
1. Em TWRP, alternar modo USB para MTP (UI) se disponível.
2. Observar se host enumera storage (limitado sem `/data`).

**Status atual:** Parcial (gadget presente; transferência real limitada).

## Ambiente B — Android stock (referência)

Já amostrado 2026-12-11:
- `mobicore`, `tee-1-0`, `teeregistry-1-0`, `gatekeeperd` **running**
- `ro.crypto.type=file`, `filenames_mode=aes-256-cts`
- fstab vendor: `fileencryption=aes-256-xts` em userdata
- Display 720×1520; touch `fts_ts`/`mtk-tpd`; câmeras/sensores OK

Usar B para diff de libs/init/props vs ramdisk TWRP (ver `TRUSTONIC-RECOVERY-INTEGRATION.md`).

## Ambiente C — Flash de nova recovery (só com autorização)

### Pré-requisitos
- [ ] Imagem em `builds/experimental/` com nome único
- [ ] SHA-256 verificado
- [ ] Rollback: L6 img + `fastboot flash recovery <L6>` **ou** dump stock recovery
- [ ] `recovery2` **não** será tocado
- [ ] Critérios de sucesso escritos abaixo
- [ ] Autorização explícita do usuário

### Critérios de sucesso (smoke)
1. Boot Vol+ → UI TWRP < 30 s
2. Touch + brilho OK
3. ADB `device` recovery + serial correto
4. `ro.twrp.version` = tag esperada
5. Mount RO system/vendor OK
6. Sem alteração de userdata/nvram

### Critérios Trustonic (fase seguinte)
7. `/dev/mobicore*` presentes
8. `ctl.start mobicore` não crasha recovery
9. keymaster_ver ≠ vazio (meta)
10. Tentativa decrypt **sem** pedir format

### Rollback
```bash
# Em LK fastboot (is-userspace: no), serial confirmado:
fastboot -s EYDYTOAQAYLROBWO flash recovery builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
```

### Riscos
- Médio: libs Trustonic quebram UI/init
- Baixo brick: só `recovery`; `recovery2` stock intacto

## Registro de sessões

| Data | Ambiente | Teste | Resultado | Log |
|------|----------|-------|-----------|-----|
| 2026-12-11 | A L5/L6 | Boot/UI/touch/ADB | Confirmado | `logs/twrp-runtime-*`, `level6-runtime-*` |
| 2026-12-11 | A L6 | SD/OTG paths | Host OK; mídia pendente | `docs/microsd-otg-validation.md` |
| 2026-12-11 | B stock | TEE/FBE props | Confirmado | `logs/stock-restore-*/34-android-validation.txt` |
| 2026-12-11 | C L9-prep | Flash recovery + smoke | Confirmado (paridade L6) | `logs/level9-flash-20261211/` |
| 2026-12-11 | C L9-prep | Trustonic/FBE | Parcial / decrypt fail | `docs/LEVEL9-HARDWARE-VALIDATION.md` |
| — | A/C | SD R/W | Não testado | — |
| — | A/C | OTG R/W | Não testado | — |

## Checklist rápido pré-flash (copiar)

```
[ ] Hash imagem
[ ] Serial EYDYTOAQAYLROBWO
[ ] Modo LK fastboot (não fastbootd)
[ ] Bateria > 40%
[ ] L6 rollback à mão
[ ] recovery2 não selecionado
[ ] Autorização do usuário colada no log
```
