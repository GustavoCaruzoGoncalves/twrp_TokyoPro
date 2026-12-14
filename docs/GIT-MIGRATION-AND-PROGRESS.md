# GIT MIGRATION AND PROGRESS

Consolidation branch: `chore/project-consolidation`  
Remote: `https://github.com/GustavoCaruzoGoncalves/twrp_TokyoPro`  
Started: 2026-12-14

## Measurable criteria (do not invent percentages)

| Area | "Complete" criterion | State |
|------|---------------------|--------|
| Versioned device tree | BoardConfig/fstab/props/init in Git aligned to 9.18.1 | Done on this branch |
| Status / limitations / HW docs | Files under `docs/` published | Done on this branch |
| Evidence | SHA manifests + MD reports (no GSI/img in Git) | Done on this branch |
| Secrets | No hardcoded passwords | Done on this branch |
| Logical commit history | `type(scope):` commits pushed | Done on this branch |
| Remote parity | Branch on GitHub; EN messages; no co-author trailers | Done on this branch |

## Steps

### E0 — Audit
Map Git, remotes, large files, secrets. Found ~13GiB local artifacts and a hardcoded sudo default (removed).

### E1 — gitignore + script security
Exclude GSI/img/venv; remove default sudo password.

### E2 — Reference and status docs
IvanIsOK analysis + status/limitations/HW/baseline/progress (English).

### E3-E6 — Device tree, Trustonic, patches, tests, README
Version 9.18.1 configuration and evidence manifests.

### E7 — Push / history cleanup
Publish branch; rewrite commit messages to English and remove `Co-authored-by` trailers via force-with-lease on the **feature branch only** (explicit request).

## Kept out of Git (local)

| Content | Reason |
|---------|--------|
| Recovery/build `*.img` | Size; SHA manifesto in Git |
| Android 17 GSI zip | Size/terms; SHA in docs |
| `artifacts/` firmware dumps | Binaries |
| `tools/mtkclient-venv` | Huge venv |
| Passwords / tokens | Never version |

## Push

- Branch: `chore/project-consolidation`
- Remote: `origin` -> https://github.com/GustavoCaruzoGoncalves/twrp_TokyoPro
- Force push to `main`/`master`: **never**
