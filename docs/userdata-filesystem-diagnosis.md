# Diagnóstico do filesystem userdata — TECTOY ON

**Data:** 2026-12-11  
**Modo:** exclusivamente leitura (sem fsck corretivo, format, wipe, repair).

## Objetivo

Separar:

1. Falha de **montagem F2FS**
2. Falha de **descriptografia FBE**
3. **Dano / wipe** da partição

## Identidade da partição

| Item | Valor |
|---|---|
| Nó | `/dev/block/by-name/userdata` (= `mmcblk0p50`) |
| Tamanho | 118 246 850 048 bytes (~110 GiB) |
| Tipo esperado (stock/TWRP) | F2FS + FBE `aes-256-xts` / `aes-256-cts:v2` |

## Testes RO realizados

### Magic F2FS

Offset típico do superbloco F2FS: byte `0x400` (1024). Leitura:

- Bytes em 1024..1039: **todos zero** (sem magia `0xF2F52010`).

### Amostras MD5 (blocos de 1 MiB)

Referência: MD5 de 1 MiB de zeros = `b6d81b360a5672d80c27430f39153e2c`.

| Offset (MiB) | MD5 | = zeros? |
|---:|---|---|
| 0 | `b6d81b360a5672d80c27430f39153e2c` | sim |
| 1024 | idem | sim |
| 4096 | idem | sim |
| 65536 | idem | sim |

Amostras anteriores (head/mid/tail via dd no Level 6) também reportaram 0% bytes não-zero.

### Interpretação vs criptografia

| Cenário | Aparência raw esperada |
|---|---|
| F2FS + FBE (conteúdo) | Superbloco F2FS **legível**; nomes/dados criptografados |
| FBE + metadata encryption | Ainda costuma haver estruturas reconhecíveis / alta entropia |
| FDE (dm-crypt full disk) | Alta entropia em todo o disco |
| Partição apagada / zerada | **Zeros** em amostragem ampla |

As amostras batem com **wipe/zero-fill ou imagem nunca formatada**, **não** com userdata FBE intacta aguardando chave.

**Caveat:** amostragem ≠ prova de 100% dos 110 GiB. Porém offsets espalhados (0 → 64 GiB) + ausência de magia F2FS tornam a hipótese de “dados criptografados intactos” **improvável**. Não se declara “dados perdidos para sempre” sem dump completo + análise forense; declara-se: **não há filesystem F2FS validável nas leituras atuais**.

## /metadata (`md_udc` / p16)

- Montagem: **sucesso** (ext4)
- Conteúdo: apenas `lost+found`
- Data de diretório observada: `2025-05-24`
- Sem `vold`, keydirs FBE, ou footprints típicos de metadata decrypt

`metadata` p17 permanece vazia/inválida (não usar).

## Separação TWRP vs armazenamento

| Sintoma | Causa mais provável |
|---|---|
| TWRP diz que não monta `/data` | Combinado: sem F2FS + sem keymaster |
| Flags FBE reconhecidas | Config TWRP OK (Level 6) |
| Decrypt CLI falha / keymaster vazio | Sem HAL Trustonic **e** sem FS |
| Corrupção Android / GSI / vendor morto | Explica perda de serviços; wipe de userdata é linha **adicional** |

## O que ainda pode ser recuperado

- Dump forense completo de userdata via mtkclient (RO) para busca de remanescentes F2FS em offsets não amostrados — **opcional, demorado (~110 GiB)**.
- Se no futuro aparecer magia F2FS: aí sim priorizar Trustonic + metadata.

## O que não fazer

- `make_f2fs`, `fsck.f2fs -f`, format, wipe, change filesystem
- Assumir que “consertar TWRP” sozinho restaura fotos/apps antigos sem evidência de FS
