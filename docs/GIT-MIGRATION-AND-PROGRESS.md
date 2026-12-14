# GIT-MIGRATION-AND-PROGRESS

Branch de consolidação: `chore/project-consolidation`  
Remoto: `https://github.com/GustavoCaruzoGoncalves/twrp_TokyoPro`  
Início: 2026-12-14

## Critérios mensuráveis (não inventar %)

| Área | Critério “completo” | Estado |
|------|---------------------|--------|
| Device tree versionado | BoardConfig/fstab/props/init no Git alinhados a 9.18.1 | Em progresso nesta migração |
| Docs status/limitações/HW | Ficheiros em `docs/` publicados | Em progresso |
| Evidências | Manifest SHA + relatórios MD (sem GSI/img no Git) | Em progresso |
| Segredos | Sem passwords hardcoded | Em progresso |
| Histórico commits lógicos | Commits `tipo(escopo):` pushados | Em progresso |
| Paridade remota | `git push` sem force; branch visível no GitHub | Pendente até push |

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

## Commits gerados

| Hash | Mensagem | Etapa |
|------|----------|-------|
| *(preenchido durante a execução)* | | |
EOF
