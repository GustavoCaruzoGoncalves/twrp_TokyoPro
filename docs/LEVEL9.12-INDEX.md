# Level 9.12 — Index (SFS4-aware persist gate)

**Scope:**code + tests + experimental build. ** No flash. ** No persist RW / RPMB / restore Store.
**Logs:** `logs/level9.12/` · **Testes:** `tests/level9.12/`  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.12-exp.img`  
**SHA-256:** `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940`

## Documentos

| Doc | Content |
|-----|----------|
| [PERSIST-GATE](LEVEL9.12-PERSIST-GATE.md) | Fluxo + props |
| [SFS4-ANALYSIS](LEVEL9.12-SFS4-ANALYSIS.md) | Limites do parser |
| [BOOTSTRAP](LEVEL9.12-BOOTSTRAP.md) | `-r` + start |
| [TESTS](LEVEL9.12-TESTS.md) | Cobertura |
| [BUILD](LEVEL9.12-BUILD.md) | Artefacto |
| [NEXT-STEPS](LEVEL9.12-NEXT-STEPS.md) | L9.13 |

## Respostas §13

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Why 18432? | Fingerprint do Store RO medido em L9.5 neste serial |
| 2 | Origem da constante? | `EXPECT_STORE_BYTES=18432` em `tokyopro_persist_mount.sh` L9.6 |
| 3 | What is SPS4? | Magic of the secure partition host container; SPS v4**inferred**; full layout **no** on NWd |
| 4 | Validable structure? | **No** with confidence in userspace — mode `diag sfs4 magic` |
| 5 | 4096 consistente? | Magic SPS4 + allign 512 + bundles — **diagnostically** yes; SWd validity **not proven** |
| 6 | Remover tamanho fixo seguro? | Replaced by **bounds+magic+RO**; removing only size **without** other checks would be unsafe** |
| 7 | Estados? | `persist.available/ready/store_*` ≠ `tee.daemon/swd/km` |
| 8 | Function `-r'? | Carregar secure drivers no start (strings daemon) |
| 9 | Bootstrap? | New gate; ‘-r’ unchanged; unclaimed swd/km |
| 10 | Testes? | **PASS** (23) + AUDIT_OK |
| 11 | Imagem? | **Sim**, experimental |
| 12 | SHA-256? | `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` |
| 13 | Writing on the device? | **None** nesta etapa |

## Restriction confirmations

| Restriction | Estado |
|-----------|--------|
| Recovery on device | **L9.6** (not flashed L9.12) |
| Persist RO / sem write | yes (no writing device operations) |
| RPMB | unwritten |
| userdata / metadata / outras | intactas |
| Provisionamento | none |
