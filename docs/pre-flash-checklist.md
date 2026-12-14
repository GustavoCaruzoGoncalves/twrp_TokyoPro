# Checklist obrigatório antes de qualquer flash permanente

## 1. Partição alvo (confirmada no LK deste aparelho)

| Item | Valor |
|---|---|
| Nome | `recovery` (alternativa `recovery2` — não usar sem motivo) |
| Tamanho | `0x2000000` = **33554432 bytes** |
| A/B | não (`slot-count: 0`) |
| Visível em | **LK fastboot** (`is-userspace: no`) |
| Visível em fastbootd | **não** |

## 2. Backup verificável (CONCLUÍDO 2026-12-11)

Pastas:

- `artifacts/device_dump_20261211-124527/`
- espelho: `D:\TWRP-TokyoPro\backups\TokyoPro_20261211-124527\`

| Partição | Bytes | SHA-256 |
|---|---:|---|
| recovery | 33554432 | b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6 |
| recovery2 | 33554432 | b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6 (=recovery) |
| boot | 33554432 | 17c6b93f17d50fb6a291c743e3c3af5219b9a265799b1d2a0588eec08b4dc01b |
| boot2 | 33554432 | 4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8 |
| vbmeta | 8388608 | d9de4f04bd265cc18e70e39bdbfe07ae05b50ce90d8c2e5f531f23a2fb5652e8 |
| vbmeta_system | 8388608 | 6810ae8aa63cafe3199a0eeb86e94e4a6d9940048e405fff2ca007b2071bd80a |
| vbmeta_vendor | 8388608 | 0d51f563ef132e04bcdb4f6d5ae08edf59532d6aef82804012f29f7071cbcd10 |
| dtbo | 8388608 | ce6740d3b08f9598710c82345808dd57229cc5f5f9d4bcc91cd22cdee39a5810 |

Método: WSL + usbipd + mtkclient BROM/kamakiri, **somente leitura**. Ver `METHOD.txt` no dump e `docs/permanent-install-authorization.md`.

## 3. Método de restauração (com backup físico)

| Cenário | Método |
|---|---|
| Recovery ruim mas LK OK | `fastboot flash recovery artifacts/device_dump_20261211-124527/recovery.img` |
| Fastboot inacessível | mtkclient `w recovery` com o dump acima (pipeline WSL/usbipd comprovado em leitura; escrita não testada) |
| Soft-brick leve | Mobile Upgrade S / Gotu2 Alcatel (oficial) — a validar download |
| Dump GitHub eng | **não** usar |

`recovery2` on-device permanece stock se **não** for flashada — mitigação adicional.

## 4. Comparação imagem original × candidata

Antes do flash:

- [ ] SHA stock `recovery` ≠ candidata (esperado)
- [ ] header_version, page_size, base/offsets compatíveis
- [ ] tamanho candidata ≤ `partition-size:recovery`
- [ ] cmdline contém `bootopt=64S3,32N2,64N2`
- [ ] DTB referencia MT6765
- [ ] Decidir política AVB (`--disable-verity/--disable-verification` em vbmeta **só** com backup)

## 5. Hardware correto

Candidata deve declarar / conter:

- platform `mt6765` / board `MT6765` / device `k62v1_64_bsp` ou `TokyoPro`
- kernel 4.9 MTK prebuilt da família 5029
- recovery size 32 MiB

## 6. Riscos AVB

- Aparelho: `unlocked: yes`, LK `secure: no`, mas props de sistema antigos mostravam verity enforcing.
- Flash de recovery custom **pode** ser revertido pelo stock ou falhar verify.
- IvanIsOK documenta necessidade possível de vbmeta com verification disabled.
- Risco: brick de recovery; mitigação = backup + LK fastboot ou mtkclient restore.

## 7. Decisão go/no-go

Flash permanente **somente** se:

1. Backup SHA-256 do aparelho físico existir e estiver arquivado.
2. Método de restore testado **pelo menos** até o ponto de ter os arquivos e comandos prontos (sem executá-los à toa).
3. Alternativas temporárias (`fastboot boot` / rebuild sem AVB-as-boot) já avaliadas.
4. Usuário ciente de que Vol+ após `fastboot reboot` é o fluxo XDA — e de que `fastboot reboot recovery` é arriscado.
