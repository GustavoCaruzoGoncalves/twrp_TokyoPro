# Compatibilidade TWRP — TokyoPro

## Hardware alvo

- TECTOY ON / TECTOY_5029Y / Alcatel 3L 2020 (família 5029)
- Codinome: TokyoPro / projeto MTK `k62v1_64_bsp`
- SoC: MT6765 (hardware string mt6762)
- Kernel: 4.9
- Boot image: header v2, page 2048, recovery 32 MiB

## Base recomendada

| Opção | Prós | Contras | Decisão |
|---|---|---|---|
| Omni twrp-9.0 (repo atual) | Já referenciado no script antigo | APIs antigas; offsets/DT inconsistentes | **Rejeitada** |
| TWRP AOSP twrp-12.1 | Porta IvanIsOK confirma boot no 5029Y | Precisa WSL + sync | **Escolhida** |
| TWRP mais novo (14+) | Mais recente | Menos validação neste SoC/kernel 4.9 | Avaliar depois do 1º boot |

## Evidência de porta existente

IvanIsOK reporta TWRP 3.7.1 funcional no Alcatel 5029Y (mesmo codinome TokyoPro):

- Touch, display, ADB, sideload, mounts, zip install
- Decrypt /data ainda não validado

Imagem de referência local: `artifacts/ref_IvanIsOK_twrp371_recovery.img`.

## Kernel prebuilt deste repo vs referência

| | Este repo `prebuilt/Image.gz-dtb` | IvanIsOK `prebuilt/kernel` |
|---|---|---|
| Tamanho | 9800629 | 9793194 |
| SHA-256 | 32A8E905…E1E205 | E0D40B7C…711AD9F |
| Formato | gzip Image + DTB anexado (magic `1f8b`) | kernel raw usado com dtb.img separado |

**Conclusão:** não são o mesmo artefato. A árvore moderna usa kernel + `dtb.img` + `dtbo.img` separados (header v2 correto).

## Caminho de bring-up (atualizado)

1. ~~Reconectar em LK fastboot~~ — feito (`k62v1_64_bsp`, recovery 32 MiB).
2. ~~`fastboot boot` IvanIsOK~~ — **transfer OK / Booting OKAY, mas NÃO iniciou TWRP** (voltou ao LK ~45 s). Ver `boot-failure-diagnosis.md`.
3. Compilar recovery própria twrp-12.1 alinhada a IvanIsOK (`omni_k62v1_64_bsp` / TokyoPro + prebuilts header v2).
4. Experimento diagnóstico futuro: imagem temporária sem footer AVB “recovery” / assinada como boot — ainda via `fastboot boot`.
5. Só então considerar flash em `recovery` **após** dump read-only SHA-256 do aparelho (`pre-flash-checklist.md`).
