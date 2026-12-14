# REFERENCE-REPOSITORY-ANALYSIS

**Referência:** [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-)  
**Licença observada:** Apache-2.0 (SebaUbuntu generator + Ivan Meštrović)  
**Análise:** 2026-12-14 (clone shallow local; sem merge automático de código)  
**Nosso projeto:** `GustavoCaruzoGoncalves/twrp_TokyoPro` — TECTOY ON TokyoPro 5029Y / TWRP 9.18.x

---

## 1. O que o projeto de referência é

Device tree clássico gerado (SebaUbuntu) para `k62v1_64_bsp` / Alcatel 3L 2020 (5029Y), produto `omni_k62v1_64_bsp`.

Afirma no README: TWRP 3.7.1 boota; touch, ADB, sideload, wipe, install ZIP, F2FS/EXT4 — **MTP NOT TESTED**.

Não contém documentação de FBE/Trustonic/MTP exclusive-open, nem linha de níveis 9.17–9.18.

---

## 2. Comparação técnica

| Área | IvanIsOK (referência) | Nosso projeto (9.18.x) |
|------|----------------------|------------------------|
| Device path | `device/tcl/k62v1_64_bsp` | `device/TCL/TokyoPro` |
| Platform | `mt6762` | `mt6765` (board real) |
| Assert / model | genérico 5029 | TokyoPro, 5029Y, TECTOY_5029Y, k62v1_64_bsp |
| Super size | hardcoded ~9 GiB (TODO) | **4789895168 / main 4787798016** (medido) |
| userdata FS type (BoardConfig) | `ext4` | **f2fs** (stock) |
| fstab `/data` | f2fs sem flags crypto | f2fs + **`encryptable=footer`** alinhado ao vendor LIVE |
| persist | montável RW implícito | **RO** (`fsflags=ro`) — política TokyoPro |
| PLATFORM_VERSION | **16.1.0** + patch 2099 (anti-rollback hack) | **10** alinhado stock v4FBP-0 (Trustonic-safe) |
| Crypto TWRP | não destacado | TW_INCLUDE_CRYPTO/FBE + máquina honesta (`DETECTION_ERROR` vs FBE falso) |
| MTP | NOT TESTED | **PASS HW** (9.17.13 + 9.18.1) exclusive-open |
| Trustonic / KM | ausente no tree público | stack Trustonic no ramdisk + política RO-TEE |
| Sideload | README: works | **PASS** TEST-ONLY (9.18.1); ROM real NOT TESTED |
| Documentação / evidências | README curto | logs + SHA + relatórios de sessão |

Kernel cmdline / header v2 / offsets / density 320 / theme portrait_hdpi: **compatíveis** (mesma família BSP).

---

## 3. O que a referência já resolveu

1. Bootimg header v2 + prebuilt kernel/dtb/dtbo pattern.  
2. Lista ampla de partições by-name no fstab.  
3. Prova pública de que TWRP 3.7.1 **boota** no 5029Y/Alcatel 3L.  
4. Sideload/ZIP/wipe reportados como funcionais (sem o rigor de hash/rollback do nosso baseline).

---

## 4. O que resolvemos de forma diferente (e porquê)

1. **PLATFORM_VERSION=10** — evita contaminar Keymaster/Trustonic (falhas históricas com OS fake).  
2. **Super/dynamic sizes reais** — evita layout errado.  
3. **Crypto honesty** — não tratar mount de `/data` como FBE decifrado.  
4. **Persist RO** — protege Store/Trustonic.  
5. **MTP exclusive-open** — corrige EBUSY em `f_mtp`.  
6. **Validação com rollback stock + PIN** — critério de segurança.  
7. Tree enxuto (exclui nano/python/bash extras) para caber em 32 MiB recovery.

---

## 5. O que pode ser aproveitado (com proveniência)

| Item | Ação sugerida (futura, não automática) | Proveniência |
|------|----------------------------------------|--------------|
| Confirmação de offsets bootimg / cmdline | Já alinhados; manter citação IvanIsOK/SebaUbuntu | Apache-2.0 |
| Experiência sideload “funciona no 5029Y” | Corrobora nosso TEST-ONLY; não substitui ROM ZIP | README IvanIsOK |
| Lista fstab de partições obscuras | Auditar uma a uma antes de expor na UI | fstab referência |
| `TW_EXTRA_LANGUAGES` | Opcional se ramdisk couber | BoardConfig ref |

**Não copiar** `PLATFORM_VERSION := 16.1.0` nem super size TODO.

---

## 6. O que não se aplica

- Assumir MTP OK só porque o resto funciona (ref: NOT TESTED; nós: validado).  
- Assumir userdata ext4.  
- Anti-rollback patch 2099 / platform 16.x no nosso baseline Trustonic.  
- Mesmo product name (`omni_k62v1_64_bsp` vs `omni_TokyoPro`).

---

## 7. O que o nosso trabalho pode complementar a referência

- Documentação de MTP exclusive-open + reconnect.  
- Política persist RO / FBE NOT SUPPORTED com evidência.  
- Manifest SHA de imagens e procedimento ADB+dd + rollback.  
- Aviso: GSI Android 17 NOT SUPPORTED neste vendor.

Sem presumir colaboração ou autorização dos mantenedores da referência.

---

## 8. Conclusão

Mesma família de dispositivo (5029Y / TokyoPro / MT676x), **bases e prioridades distintas**.  
A referência é um port inicial útil; o nosso tree é uma linha de engenharia orientada a Trustonic, crypto honesta e validação HW com rollback.

Nenhuma alteração funcional foi feita **só** por causa desta análise nesta consolidação Git — apenas documentação e alinhamento de versão já validada (9.18.1).
EOF

