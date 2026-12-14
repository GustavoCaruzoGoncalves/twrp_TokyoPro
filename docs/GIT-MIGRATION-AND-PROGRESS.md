# GIT-MIGRATION-AND-PROGRESS

Branch de consolidação: `chore/project-consolidation`  
Remoto: `https://github.com/GustavoCaruzoGoncalves/twrp_TokyoPro`  
Início: 2026-12-14

## Critérios mensuráveis (não inventar %)

| Área | Critério “completo” | Estado |
|------|---------------------|--------|
| Device tree versionado | BoardConfig/fstab/props/init no Git alinhados a 9.18.1 | Consolidado nesta branch |
| Docs status/limitações/HW | Ficheiros em `docs/` publicados | Consolidado nesta branch |
| Evidências | Manifest SHA + relatórios MD (sem GSI/img no Git) | Consolidado nesta branch |
| Segredos | Sem passwords hardcoded | Consolidado nesta branch |
| Histórico commits lógicos | Commits `tipo(escopo):` pushados | Consolidado nesta branch |
| Paridade remota | `git push` sem force; branch visível no GitHub | Publicado no GitHub |

Atualize a coluna “Estado” e a tabela de etapas abaixo após cada commit.

## Etapas

### E0 — Auditoria
- **Objetivo:** mapear Git, remotes, grandes ficheiros, segredos.
- **Encontrado:** repo já em `GustavoCaruzoGoncalves/twrp_TokyoPro`; branch antiga `level9.4-trustonic-autostart`; ~13 GiB locais (logs/GSI/artifacts); password sudo default em scripts; imagens fora do Git já parcial via `.gitignore`.
- **Alterado:** (nenhum ainda nesta etapa documental inicial).
- **Testes:** `gh auth status` OK; hashes imutáveis verificados.
- **Commit:** *(preenchido após commits)*

### E1 — .gitignore + segurança scripts
- **Objetivo:** não publicar GSI/img/venv; remover default `2512`.
- **Arquivos:** `.gitignore`, `scripts/tokyopro-device.sh`, `scripts/stock-restore-from-twrp.sh`

### E2 — Documentação de referência e status
- **Objetivo:** análise IvanIsOK + status/limitações/HW/baseline/progresso.
- **Arquivos:** `docs/*`

### E3 — Device tree 9.18.1 (makefiles/fstab/props/init)
- **Objetivo:** versionar configuração validada.

### E4 — Recovery ramdisk Trustonic/USB/scripts
- **Objetivo:** init + vendor Trustonic relevantes.

### E5 — patches / tests / tools (leves)
- **Objetivo:** reproducibilidade offline.

### E6 — README + manifest builds
- **Objetivo:** entrada profissional no GitHub.

### E7 — Push
- **Objetivo:** publicar branch sem force.

---

## Fora do Git (preservado localmente)

| Conteúdo | Motivo |
|----------|--------|
| `*.img` recovery/builds | 32 MiB×N; manifest SHA no Git |
| GSI Android 17 zip (~1.75 GiB) | termos/tamanho; SHA em docs |
| `artifacts/` firmware dumps | binários stock; risco legal/tamanho |
| `tools/mtkclient-venv` | venv enorme |
| passwords / tokens | nunca versionar |

---


## Commits gerados (atualizado)

```
d5ed054 docs(history): arquiva relatórios LEVEL9 e sidecars SHA-256
d4482a8 docs(readme): publica README profissional e manifests 9.18.x
fd6dfbf build(prebuilt): atualiza kernel/dtb/dtbo e sepolicy do device
baa3205 test(host): adiciona suites e harnesses offline TokyoPro
8f79943 feat(mtp): preserva patches exclusive-open e crypto honesty
f79fd5f feat(recovery): adiciona helpers e política system no ramdisk
8ac7461 feat(trustonic): troca stack Microtrust por Trustonic stock-aligned
665bb7e feat(recovery): atualiza init USB/Trustonic e props de nível
a536f48 build(recovery): alinha device tree à linha 9.18.1 FULL-DEV
93fe1e4 docs(project): documenta status, HW, limitações e análise IvanIsOK
2a07556 security(scripts): remove password sudo hardcoded dos helpers
ca26e58 chore(gitignore): exclui imagens grandes, GSI, venvs e dumps
```
EOF


## Push

- Branch: `chore/project-consolidation`
- Remote: `origin` → https://github.com/GustavoCaruzoGoncalves/twrp_TokyoPro
- Tip: `4c8b7eb` (+ este commit)
- Force push: **não**
