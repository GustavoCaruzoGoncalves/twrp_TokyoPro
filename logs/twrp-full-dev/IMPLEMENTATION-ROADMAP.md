# IMPLEMENTATION-ROADMAP — 9.18.0-FULL-DEV

** Principle:** HOST-first. No flash until clearance. Do not return MTP/ADB/GUI/Touch/Persist RO.

Unchangeable artifacts: 9.17.11, 9.17.12, 9.17.13, stock `b3d2457f...`.

---

## Fase 0 — Congelar baseline (feito)

- [x] MTP-FULL-PASS 9.17.13  
- [x] Stock + PIN PASS  
- [x] Auditoria matriz + FBE  

## Phase 1 — Honest Crypto Detection (offline)

1. Separate fstab**recovery policy**from runtime detection**(`ro.crypto. state` of last OS, presence `user keys`, fscrypt policies).
2. Avoid marking `Is Decrypted' just because mount F2FS opened in unencrypted volume.
3. Unit tests/offline scripts with fixtures: unencrypted / FBE locked / FBE unlocked.
4. **Do not** show password screen if `unencrypted`.

* *Delivery:** candidate patch + report; build `9.18.0-FULL-DEV' without flash.

## Phase 2 — USB quality (MTP regression)

1. Smooth loop `run() returned` post-session (backoff/wait UDC).
2. documented cable reconnection.
3. Offline sims + (futuro) um HW test controlado.

## Fase 3 — Backup / Restore

1. Inventory flashable vs logical super partitions.
2. Backup boot/recovery/super slices as supported.
3. Userdata: Only with clear crypto policy.
4. Hash/verify.  
5. Restore seletiva com guards de tamanho/nome.  

Offline: dry-run on dump images; HW with only auth.

## Phase 4 — Installation

1. ZIP installer smoke with disposable test ZIP (in future HW).
2. ADB sideload.  
3. Flash img with size ≤ partition validation.
4. Logs completos.

## Fase 5 — FBE real (bloqueado)

**Gate:** explicit authorization + accepted wipe + green TEE.

1. Reversible plan already in 'baseline-freeze-20261214/fbe/'.
2. Unlock Implementation **No successful stubs.
3. Prompt only when 'encrypted' real.
4. CE average validation + MTP refresh.

Until then: keep stub REFUSED in line RO-inspect / builds without auth FBE.

## Fase 6 — Ferramentas opcionais

- Reavaliar `TW_EXCLUDE_BASH/NANO` (tamanho 32 MiB).  
- microSD teste HW.

## Ordem sugerida de builds offline

| Tag | Content |
|---|---|
| `9.18.0-FULL-DEV` | branch docs + crypto detection + MTP reconnect polish |
| `9.18.1-BACKUP-DEV` | backup/restore gates |
| `9.18.2-INSTALL-DEV` | zip/sideload |
| `9.19.x-FBE-DEV` | only after auth FBE |

Cada um: size 32 MiB, SHA-256, manifest, regression checklist MTP/ADB/GUI.
