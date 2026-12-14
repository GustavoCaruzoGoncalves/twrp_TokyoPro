# Validação MicroSD e USB-OTG — TECTOY ON

**Data:** 2026-12-11  
**TWRP:** Level 6 exp (`3.7.1_12-TokyoPro-level6-exp`)  
**Estado:** caminhos de hardware confirmados; **mídia física ainda não testada** (sem cartão / sem pendrive).

## Caminhos (sysfs) — confirmados no aparelho

| Função | Path |
|---|---|
| MicroSD host | `/devices/platform/externdevice/mmc_host/mmc1` |
| USB OTG | `/devices/platform/mt_usb/musb-hdrc/usb1` |

`recovery.fstab` Level 6:

```
/external_sd auto /devices/platform/externdevice/mmc_host/mmc1* ...
/usb_otg     auto /devices/platform/mt_usb/musb-hdrc* ...
```

## Resultados sem mídia (2026-12-11)

| Teste | Resultado |
|---|---|
| `ls` sysfs mmc1 | Presente (`device`, `power`, `uevent`, …) |
| `ls` sysfs usb1 | Presente (incl. `1-0:1.0`, `authorized`, …) |
| `/dev/block/mmcblk1*` | **Ausente** (esperado sem cartão) |
| `/dev/block/sd*` | **Ausente** (esperado sem pendrive) |
| `/proc/partitions` | Só `mmcblk0*` + `dm-*` + ram |

Conclusão parcial: **host controllers OK**; enumeração de storage depende de inserção física.

## Procedimento quando houver cartão MicroSD

Somente leitura nos testes iniciais (não formatar mídia do usuário).

1. Inserir cartão com TWRP já em execução (ou reiniciar recovery com cartão).
2. Registrar:
   ```
   ls /sys/devices/platform/externdevice/mmc_host/mmc1
   ls /dev/block/mmcblk1*
   cat /proc/partitions | grep mmcblk1
   ```
3. Identificar filesystem: `blkid` / `file -s` se disponível.
4. Montar RO: `mount -t auto -o ro /dev/block/mmcblk1p1 /tmp/sd`
5. Listar e ler 1 arquivo conhecido.
6. `umount /tmp/sd`
7. Remover cartão; confirmar desaparecimento de `mmcblk1`.
8. Anexar logs em `logs/microsd-otg-YYYYMMDD/`.

## Procedimento quando houver pendrive OTG

1. Conectar OTG + pendrive.
2. Registrar:
   ```
   ls /sys/devices/platform/mt_usb/musb-hdrc/usb1
   ls /dev/block/sd*
   cat /proc/partitions | grep sd
   dmesg | tail -50
   ```
3. Montar RO, ler arquivo, desmontar.
4. Remover e confirmar desenumeração.

## Critérios de sucesso

- Detecção inserção/remoção
- Capacidade e FS identificados
- Leitura RO OK
- Umount limpo
- Sem escrita destrutiva

## Pendências

- [ ] Teste físico MicroSD
- [ ] Teste físico OTG
- [ ] (Opcional) MTP com storage externo montado
