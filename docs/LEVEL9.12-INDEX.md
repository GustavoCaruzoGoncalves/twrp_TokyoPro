# Level 9.12 — Índice (SFS4-aware persist gate)

**Escopo:** código + testes + build experimental. **Sem flash.** Sem persist RW / RPMB / restore Store.  
**Logs:** `logs/level9.12/` · **Testes:** `tests/level9.12/`  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.12-exp.img`  
**SHA-256:** `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940`

## Documentos

| Doc | Conteúdo |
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
| 1 | Porquê 18432? | Fingerprint do Store RO medido em L9.5 neste serial |
| 2 | Origem da constante? | `EXPECT_STORE_BYTES=18432` em `tokyopro_persist_mount.sh` L9.6 |
| 3 | O que é SFS4? | Magic do contentor host da secure partition; SFS v4 **inferido**; layout completo **não** no NWd |
| 4 | Estrutura validável? | **Não** com confiança no userspace — modo `diag_sfs4_magic` |
| 5 | 4096 consistente? | Magic SFS4 + align 512 + bounds — **diagnosticamente** sim; validade SWd **não** provada |
| 6 | Remover tamanho fixo seguro? | Substituído por **bounds+magic+RO**; remover só o tamanho **sem** outros checks seria **inseguro** |
| 7 | Estados? | `persist.available/ready/store_*` ≠ `tee.daemon/swd/km` |
| 8 | Função `-r`? | Carregar secure drivers no start (strings daemon) |
| 9 | Bootstrap? | Gate novo; `-r` inalterado; swd/km não reivindicados |
| 10 | Testes? | **PASS** (23) + AUDIT_OK |
| 11 | Imagem? | **Sim**, experimental |
| 12 | SHA-256? | `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` |
| 13 | Escrita no device? | **Nenhuma** nesta etapa |

## Confirmações de restrição

| Restrição | Estado |
|-----------|--------|
| Recovery no aparelho | **L9.6** (não flasheada L9.12) |
| Persist RO / sem write | sim (sem operações device de escrita) |
| RPMB | sem escrita |
| userdata / metadata / outras | intactas |
| Provisionamento | nenhum |
