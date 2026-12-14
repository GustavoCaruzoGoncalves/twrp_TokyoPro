# Diagnosis of filesystem userdata — TECTY ON

**Date:** 2026-12-11  
** Mode:** Read only (without corrective fsck, format, wipe, repair).

## Objective

Separar:

1. F2FS mounting failure****
2. Falha de **descriptografia FBE**
3. **Partition damage/wipe**

## Partition identity

| Item | Valor |
|---|---|
| Node | `/dev/block/by-name/userdata` (= `mmcblk0p50`) |
| Tamanho | 118 246 850 048 bytes (~110 GiB) |
| Tipo esperado (stock/TWRP) | F2FS + FBE `aes-256-xts` / `aes-256-cts:v2` |

## Testes RO realizados

### Magic F2FS

Typical F2FS superblock offset: byte `0x400` (1024). Reading:

- Bytes em 1024..1039: **todos zero** (sem magia `0xF2F52010`).

### Amostras MD5 (blocos de 1 MiB)

Reference: MD5 of 1 MiB of zeros = `b6d81b360a5672d80c27430f39153e2c`.

| Offset (MiB) | MD5 | = zeros? |
|---:|---|---|
| 0 | `b6d81b360a5672d80c27430f39153e2c` | sim |
| 1024 | idem | sim |
| 4096 | idem | sim |
| 65536 | idem | sim |

Previous samples (head/mid/tail via dd in Level 6) also reported 0% non-zero bytes.

### Interpretation vs encryption

| Scene | Expected raw appearance |
|---|---|
| F2FS + FBE (content) | Superblock F2FS **readable**; encrypted names/data |
| FBE + metadata encryption | There are still recognizable / high entropy structures |
| FDE (dm-crypt full disk) | Alta entropia em todo o disco |
| Partition deleted / zeroed | **Zeros** em amostragem ampla |

The samples match **wipe/zero-fill or never formatted image**, **not** with FBE userdata intact waiting key.

**Caveat:** Sample  But scattered offsets (0 → 64 GiB) + absence of F2FS magic make the hypothesis of “encrypted data intact” ** Unlikely**. It is not declared “data lost forever” without complete dump + forensic analysis; it is declared: ** There is no valid F2FS filesystem in current readings**.

## /metadata (`md_udc` / p16)

- Assembly: **success** (ext4)
- Content: only ‘lost+found’
- Observed directory date: `2025-05-24`
- No ‘vold’, FBE keydirs, or typical metadata decrypt footprints

`metadata` p17 remains empty/invalid (do not use).

## TWRP separation vs storage

| Sintoma | Most likely cause |
|---|---|
| TWRP says it does not mount `/date` | Combinado: sem F2FS + sem keymaster |
| Flags FBE reconhecidas | Config TWRP OK (Level 6) |
| Decrypt CLI falha / keymaster vazio | Sem HAL Trustonic **e** sem FS |
| Android Corruption / GSI / Dead Vendor | Explains loss of services; userdata wipe is line **additional** |

## O que ainda pode ser recuperado

- Complete forensic dump of userdata via mtkclient (RO) to search for F2FS remnants in unsampled offsets — **optional, time-consuming (~110 GiB)**.
- If in the future there will be magic F2FS: there you have to prioritize Trustonic + methadata.

## What not to do

- `make_f2fs`, `fsck.f2fs -f`, format, wipe, change filesystem
- Assuming that “fix TWRP” alone restores old photos/apps without FS evidence
