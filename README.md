# TWRP — TECTOY ON TokyoPro (5029Y)

Device tree e documentação para **TeamWin Recovery Project 3.7.1_12** no **TECTOY ON / Alcatel TokyoPro 5029Y** (MediaTek **MT6765** / `k62v1_64_bsp`).

| Campo | Valor |
|-------|-------|
| Firmware stock de referência | **v4FBP-0** (Android 10 / API 29) |
| Última recovery FULL-DEV validada | **9.18.1** |
| SHA-256 (9.18.1) | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Estado da linha 9.18.x | **Congelada** (2026-12-14) |
| Recovery no aparelho após validação | **Stock** `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| `POST-9.18.1-ROLLBACK-PIN` | **PASS** |

## Objetivo

Construir uma recovery utilizável e **segura** para este aparelho: GUI, ADB, MTP, instalação controlada e backup — **sem** comprometer Trustonic/TEE, persist, nem inventar suporte a FBE/GSI.

Prioridade actual do ecossistema do autor: **kernel 4.19** e **Custom ROM**. A TWRP fica como infraestrutura congelada até nova solicitação explícita.

## O que foi validado em hardware

- Flash + readback SHA da recovery (`mmcblk0p4` via ADB+`dd`)
- Boot, GUI, touch, ADB
- Persist **somente leitura**
- MTP: listagem, transferência nos dois sentidos, integridade SHA-256, reconexão, exclusive-open (`reusing fd`)
- Backup da partição **boot** (imagem; **sem** restore)
- ADB Sideload com pacote **TEST-ONLY**
- Rollback para recovery stock + Magisk 28.1 + Trustonic/Keymaster/Gatekeeper + TEE HALTED=0 + PIN

Detalhes: [`docs/HARDWARE-VALIDATION.md`](docs/HARDWARE-VALIDATION.md)

## Limitações (não omitir)

| Item | Classe |
|------|--------|
| FBE unlock / CE | **NOT SUPPORTED** |
| Crypto UI “UNENCRYPTED” | **PARTIAL** (`DETECTION_ERROR` por props vs markers) |
| ZIP Install (ficheiro) | **PARTIAL** |
| Restore físico | **NOT TESTED** nas sessões autorizadas |
| Sideload de ROM de produção | **NOT TESTED** |
| GSI Android 17 boot | **NOT SUPPORTED** |
| `fastboot boot` recovery | **NOT SUPPORTED** neste fluxo |

Ver [`docs/KNOWN-LIMITATIONS.md`](docs/KNOWN-LIMITATIONS.md)

## Build (resumo)

Tree pensado para **minimal-manifest TWRP 12.1** / `omni_TokyoPro-eng`.

```bash
# Exemplo (ajuste TWRP_ROOT)
export ALLOW_MISSING_DEPENDENCIES=true
# Coloque este device tree em device/TCL/TokyoPro dentro do source TWRP
source build/envsetup.sh
lunch omni_TokyoPro-eng
mka recoveryimage
```

Script auxiliar no tree: `twrp-build.sh` (requer source tree completo).

Imagens `.img` **não** entram no Git — veja [`builds/IMMUTABLE-IMAGE-MANIFEST.md`](builds/IMMUTABLE-IMAGE-MANIFEST.md).

## Testes

- Offline / HOST: `logs/twrp-full-dev/9.18.x/tests/` e `tests/` (harnesses; não confundir com HW)
- Hardware: relatórios em `docs/HARDWARE-VALIDATION-9.18.1.md` e `logs/twrp-full-dev/`

**Não** faça flash sem autorização; após qualquer sessão experimental, restaure stock e valide PIN.

## Documentação

| Doc | Conteúdo |
|------|----------|
| [`docs/PROJECT-STATUS.md`](docs/PROJECT-STATUS.md) | Estado final / congelamento |
| [`docs/TWRP-9.18.1-BASELINE.md`](docs/TWRP-9.18.1-BASELINE.md) | Baseline recovery/aparelho |
| [`docs/REFERENCE-REPOSITORY-ANALYSIS.md`](docs/REFERENCE-REPOSITORY-ANALYSIS.md) | Comparação com tree público 5029Y |
| [`docs/GIT-MIGRATION-AND-PROGRESS.md`](docs/GIT-MIGRATION-AND-PROGRESS.md) | Migração Git e progresso |
| [`docs/RESUMPTION-ROADMAP.md`](docs/RESUMPTION-ROADMAP.md) | Como retomar TWRP no futuro |

## Agradecimentos e referências

- [TeamWin / TWRP](https://twrp.me/)
- Device tree generator (SebaUbuntu) — SPDX Apache-2.0
- Trabalho público de **Ivan Meštrović** no tree [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-) — útil como referência de boot inicial no 5029Y; **não implica colaboração ou endosso**. Análise: `docs/REFERENCE-REPOSITORY-ANALYSIS.md`
- Comunidade XDA / documentação MediaTek Treble

## Licença

Ficheiros do generator e partes herdadas: Apache-2.0 onde indicado nos cabeçalhos. Documentação e patches específicos TokyoPro: ver cabeçalhos individuais.
EOF
