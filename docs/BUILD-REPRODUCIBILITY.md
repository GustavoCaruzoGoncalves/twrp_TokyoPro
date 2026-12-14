# Reprodutibilidade de build — TokyoPro (Mint)

## Policy

- Compile **only in ext4 (`~/android/twrp-src`).
- **No** overwrite original Level 5/6/7/8.
- Mint outputs → `builds/mint-repro/`.
- Builds AOSP/TWRP ** are bit-identical between hosts (tiestamps, paths, ccache). Compare size, structure and behavior; hash only as a reference of the generated artifact.

## Level 8 reference (WSL/Windows)

| Campo | Valor |
|-------|--------|
| File | `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img` |
| SHA-256 | `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` |
| Tamanho | 33554432 (32 MiB) |
| Flash | No, no, no. |

## Como reproduzir no Mint

```bash
source ~/android/env-tokyopro.sh
# 1) Sync (once/when necessary)
cd ~/android/twrp-src
repo sync -c -j$(nproc) --fetch-submodules --no-clone-bundle --no-tags

# 2) Build
LEVEL_TAG=level8-mint-repro bash ~/android/twrp_TokyoPro/scripts/build-recovery-mint.sh
```

Equivalente: `~/android/twrp_TokyoPro/twrp-build.sh`.

## Comparison checklist

1. Build exit 0; `recovery.img` existe em `out/target/product/TokyoPro/`.
2. Tamanho ≈ 32 MiB (limitado por `BOARD_RECOVERYIMAGE_PARTITION_SIZE`).
3. `file` / `unpack bootimg` — coherent header boot/recovery.
4. Ramdisk contains Subset Trustonic Level 8 (disabled services).
5. Registrar SHA-256 do novo artefato em `builds/mint-repro/*.sha256` + log em `~/android/logs/`.
6. **No** replace the original Level 8 even if the hash differs.

## Non-determinism factors

- Clock / `BUILD NUMBER` / built-in absolute paths.
- JDK host version (use 17).
- Diffs de `repo` tip vs sync anterior.
- ccache on (`USE CCACHE=1`) — accelerates; does not guarantee stable hash.

## Host tipado

Ver `docs/MINT-ENVIRONMENT.md` e `~/android/logs/tool-versions.txt`.

## Mint result (2026-12-11)

| Campo | Valor |
|-------|--------|
| Artefato | `builds/mint-repro/twrp-TokyoPro-20261211-162706-level8-mint-repro.img` |
| Tamanho | 33554432 (igual ao L8) |
| SHA-256 | see `*.sha256' in directory |
| Tempo de build | ~12:43 (clean tree, sem ccache) |
| L8 original | **not overwritten**; SHA `56f58bc9...34af` intact |
| Hash vs L8 | Different (expected — non-deterministic between hosts/syncs) |
| Estrutura | recovery.img 32 MiB; build completed successfully |

Note: Host cache (/usr/bin) failed RO FS under `PWD=/proc/self/cwd`; build Mint uses `USE CCACHE=0`.

