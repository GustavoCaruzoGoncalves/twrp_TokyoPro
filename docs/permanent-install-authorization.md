# Ponto de autorização — instalação permanente (NÃO EXECUTADO)

**Status:** backup físico validado · imagem candidata aprovada tecnicamente · **aguardando confirmação explícita do usuário antes de qualquer `flash`.**

## 1. Backup da recovery original (concluído)

| Campo | Valor |
|---|---|
| Origem | Partição física `recovery` do aparelho `EYDYTOAQAYLROBWO` (TECTOY ON / TokyoPro) |
| Método | **Somente leitura** mtkclient via WSL2 + usbipd (BROM USB `0e8d:0003`) + kamakiri MT6765 |
| Arquivo | `artifacts/device_dump_20261211-124527/recovery.img` |
| Cópia independente | `D:\TWRP-TokyoPro\backups\TokyoPro_20261211-124527\recovery.img` |
| Tamanho | **33554432** bytes (`0x2000000`) |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Validação partição | Tamanho = `partition-size:recovery` do LK; header boot v2; cmdline `JRD_VERSION_MARK_R4FBP0P0CX00`; DTB MT6765 |
| `recovery2` | **Mesmo SHA-256** (espelho idêntico on-device) |

Demais dumps (mesma sessão, mesmas pastas): `boot`, `boot2`, `vbmeta`, `vbmeta_system`, `vbmeta_vendor`, `dtbo` — ver `manifest.json` / `SHA256SUMS.txt`.

## 2. Recuperação — o que é (e não é) garantia

### Caminho real de restore (preferencial)

Com **LK fastboot** acessível (`is-userspace: no`):

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery artifacts/device_dump_20261211-124527/recovery.img
```

Opcional (só se `recovery2` também for alterada):

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery2 artifacts/device_dump_20261211-124527/recovery2.img
```

### Caminho emergencial

- mtkclient **write** via o mesmo pipeline WSL/usbipd/kamakiri (comprovado para **leitura**; escrita **não testada** nesta fase).
- Ferramenta oficial Alcatel/TCL (Mobile Upgrade) — não validada aqui.

### Limitações (não negociáveis)

- Backup **não** inclui `preloader`, `lk`, `lk2`, `tee*`, `nvram`, `seccfg`, GPT completa.
- Se o LK deixar de enumerar e o BROM/kamakiri falhar, este conjunto **não** é brick-recovery total.
- Dump GitHub eng **não** substitui estes arquivos.
- Ter `recovery2` idêntico à stock **no aparelho** é mitigação extra **somente enquanto não flasharmos `recovery2`**.

## 3. Validação da imagem candidata

Arquivo: `builds/twrp-TokyoPro-20261211-122451-unofficial.img`  
SHA-256 confirmado: `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18`  
Tamanho: **33554432** (= partição `recovery`).

| Item | Stock físico | Nossa imagem | IvanIsOK | Veredito |
|---|---|---|---|---|
| Header | v2 | v2 | v2 | OK |
| page_size | 2048 | 2048 | 2048 | OK |
| kernel_addr | 0x40080000 | 0x40080000 | 0x40080000 | OK |
| ramdisk_addr | 0x51b00000 | 0x51b00000 | 0x51b00000 | OK |
| tags_addr | 0x47880000 | 0x47880000 | 0x47880000 | OK |
| cmdline bootopt | 64S3,32N2,64N2 | igual | igual | OK |
| JRD mark | R4FBP0P0CX00 | R4FAY0Y0CX00 | R4FAY0Y0CX00 | aceitável (porta 5029Y) |
| Kernel SHA | 32a8e905… (stock) | e0d40b7c… (=Ivan) | e0d40b7c… | porta TWRP, não stock |
| DTB SHA | a7fc23fd… | a7fc23fd… | a7fc23fd… | **idêntico ao stock** |
| DTBO SHA | a654adf7… | a654adf7… | a654adf7… | **idêntico ao stock** |
| Ramdisk | ~6.8 MiB stock | ~18.6 MiB TWRP | ~18.3 MiB TWRP | esperado |
| AVB footer | sim (avbtool 1.1.0) | sim (1.2.0) | sim (1.2.0) | presente |
| Cabe na partição | 32 MiB | 32 MiB | 32 MiB | OK |

`fastboot boot` falhou em runtime para IvanIsOK e para a nossa (H1/H2). Isso **não** invalida flash em `recovery` + Vol+.

## 4. Procedimento de instalação (MediaTek / este unit)

### Partição correta

- **Alvo:** `recovery` (LK), tamanho `0x2000000`.
- **Não** usar `boot` / `boot2` para TWRP permanente neste layout.
- **`recovery2`:** espelho stock; **não flashar** na primeira tentativa (mantém cópia stock no eMMC).
- Visível em LK (`is-userspace: no`); **não** em fastbootd.

### AVB

- Aparelho: `unlocked: yes`, `secure: no`.
- SBC/SLA/DAA ativos no BROM (por isso o dump precisou de kamakiri).
- Flash de recovery custom **pode** exigir vbmeta com verification disabled em alguns units; backups de `vbmeta*` estão prontos.
- **Primeira tentativa:** só `recovery`, sem tocar vbmeta.

### Boot na recovery física

1. Após flash: `fastboot reboot` (ou Power off).
2. Entrar com **Vol+ + Power** (procedimento documentado XDA / `docs/recovery-procedure.md`).
3. **Não** usar `fastboot reboot recovery` se a imagem falhar (risco de loop difícil).

### Alinhamento XDA / 5029Y

- Porta IvanIsOK (Alcatel 3L 2020 / 5029Y / TokyoPro) recomenda flash em `recovery` + Vol+.
- Este unit: mesmo codinome LK `k62v1_64_bsp`, serial TECTOY, mark `R4FBP0P0CX00` — família correta; não é genérico “qualquer MT6765”.

## 5. Comando exato de instalação (NÃO EXECUTAR até autorização)

Pré-requisitos no momento do flash:

- Aparelho em **LK fastboot** (`fastboot getvar is-userspace` → `no`)
- Serial `EYDYTOAQAYLROBWO`
- Backup e mirror intactos (SHA acima)

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery C:\Users\Administrator\Documents\twrp_TokyoPro\builds\twrp-TokyoPro-20261211-122451-unofficial.img
```

Depois (entrada manual):

```text
fastboot -s EYDYTOAQAYLROBWO reboot
```

Imediatamente segurar **Vol+** (com Power conforme necessário) até a recovery.

### Restore de emergência (se TWRP não iniciar)

```text
fastboot -s EYDYTOAQAYLROBWO flash recovery C:\Users\Administrator\Documents\twrp_TokyoPro\artifacts\device_dump_20261211-124527\recovery.img
fastboot -s EYDYTOAQAYLROBWO reboot
```

---

**Aguardando autorização explícita do usuário para executar o `flash`.**
