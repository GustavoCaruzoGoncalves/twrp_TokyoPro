# Reprodutibilidade de build — TokyoPro (Mint)

## Política

- Compilar **apenas** em ext4 (`~/android/twrp-src`).
- **Não** sobrescrever Level 5/6/7/8 originais.
- Saídas Mint → `builds/mint-repro/`.
- Builds AOSP/TWRP **não** são bit-idênticos entre hosts (timestamps, paths, ccache). Comparar tamanho, estrutura e comportamento; hash só como referência do artefato gerado.

## Level 8 de referência (WSL/Windows)

| Campo | Valor |
|-------|--------|
| Arquivo | `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img` |
| SHA-256 | `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` |
| Tamanho | 33554432 (32 MiB) |
| Flash | Não |

## Como reproduzir no Mint

```bash
source ~/android/env-tokyopro.sh
# 1) Sync (uma vez / quando necessário)
cd ~/android/twrp-src
repo sync -c -j$(nproc) --fetch-submodules --no-clone-bundle --no-tags

# 2) Build
LEVEL_TAG=level8-mint-repro bash ~/android/twrp_TokyoPro/scripts/build-recovery-mint.sh
```

Equivalente: `~/android/twrp_TokyoPro/twrp-build.sh`.

## Checklist de comparação

1. Build exit 0; `recovery.img` existe em `out/target/product/TokyoPro/`.
2. Tamanho ≈ 32 MiB (limitado por `BOARD_RECOVERYIMAGE_PARTITION_SIZE`).
3. `file` / `unpack_bootimg` — header boot/recovery coerente.
4. Ramdisk contém subset Trustonic Level 8 (serviços disabled).
5. Registrar SHA-256 do novo artefato em `builds/mint-repro/*.sha256` + log em `~/android/logs/`.
6. **Não** substituir o Level 8 original mesmo se o hash diferir.

## Fatores de não-determinismo

- Relógio / `BUILD_NUMBER` / paths absolutos embutidos.
- Versão do host JDK (usar 17).
- Diffs de `repo` tip vs sync anterior.
- ccache ligado (`USE_CCACHE=1`) — acelera; não garante hash estável.

## Host tipado

Ver `docs/MINT-ENVIRONMENT.md` e `~/android/logs/tool-versions.txt`.

## Resultado Mint (2026-12-11)

| Campo | Valor |
|-------|--------|
| Artefato | `builds/mint-repro/twrp-TokyoPro-20261211-162706-level8-mint-repro.img` |
| Tamanho | 33554432 (igual ao L8) |
| SHA-256 | ver `*.sha256` no diretório |
| Tempo de build | ~12:43 (clean tree, sem ccache) |
| L8 original | **não sobrescrito**; SHA `56f58bc9…34af` intacto |
| Hash vs L8 | Diferente (esperado — não determinístico entre hosts/syncs) |
| Estrutura | recovery.img 32 MiB; build completed successfully |

Nota: `ccache` do host (/usr/bin) falhou com RO FS sob `PWD=/proc/self/cwd`; build Mint usa `USE_CCACHE=0`.

