# IMPLEMENTATION-ROADMAP — 9.18.0-FULL-DEV

**Princípio:** HOST-first. Sem flash até autorização. Não regressar MTP/ADB/GUI/Touch/Persist RO.

Artefactos imutáveis: 9.17.11, 9.17.12, 9.17.13, stock `b3d2457f…`.

---

## Fase 0 — Congelar baseline (feito)

- [x] MTP-FULL-PASS 9.17.13  
- [x] Stock + PIN PASS  
- [x] Auditoria matriz + FBE  

## Fase 1 — Detecção crypto honesta (offline)

1. Separar fstab **recovery policy** de **detecção runtime** (`ro.crypto.state` do last OS, presença `user_keys`, políticas fscrypt).  
2. Evitar marcar `Is_Decrypted` só porque o mount F2FS abriu em volume unencrypted.  
3. Testes unitários/scripts offline com fixtures: unencrypted / FBE locked / FBE unlocked.  
4. **Não** mostrar ecrã de senha se `unencrypted`.  

**Entrega:** patch candidato + relatório; build `9.18.0-FULL-DEV` sem flash.

## Fase 2 — Qualidade USB (regressão MTP)

1. Suavizar loop `run() returned` pós-sessão (backoff / wait UDC).  
2. Reconexão cabo documentada.  
3. Offline sims + (futuro) um HW test controlado.

## Fase 3 — Backup / Restore

1. Inventário partições flasháveis vs logical super.  
2. Backup boot/recovery/super slices conforme suportado.  
3. Userdata: só com política crypto clara.  
4. Hash/verify.  
5. Restore seletiva com guards de tamanho/nome.  

Offline: dry-run em imagens dump; HW só com auth.

## Fase 4 — Instalação

1. ZIP installer smoke com ZIP de teste descartável (em HW futuro).  
2. ADB sideload.  
3. Flash img com validação size ≤ partition.  
4. Logs completos.

## Fase 5 — FBE real (bloqueado)

**Gate:** autorização explícita + aceite de wipe + TEE verde.

1. Plano reversível já em `baseline-freeze-20261214/fbe/`.  
2. Implementação unlock **sem** stubs de sucesso.  
3. Prompt só quando `encrypted` real.  
4. Validação CE media + MTP refresh.  

Até lá: manter stub REFUSED na linha RO-inspect / builds sem auth FBE.

## Fase 6 — Ferramentas opcionais

- Reavaliar `TW_EXCLUDE_BASH/NANO` (tamanho 32 MiB).  
- microSD teste HW.

## Ordem sugerida de builds offline

| Tag | Conteúdo |
|---|---|
| `9.18.0-FULL-DEV` | branch docs + detecção crypto + MTP reconnect polish |
| `9.18.1-BACKUP-DEV` | backup/restore gates |
| `9.18.2-INSTALL-DEV` | zip/sideload |
| `9.19.x-FBE-DEV` | só após auth FBE |

Cada um: size 32 MiB, SHA-256, manifest, regression checklist MTP/ADB/GUI.
