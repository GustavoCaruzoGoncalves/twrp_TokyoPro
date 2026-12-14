# RESTORE-IMPLEMENTATION — 9.18.x

## Compulsory prior validation

Before writing (future HW):

1. Device match (`TokyoPro` / `TECTOY_5029Y`)
2. Partition name allowlist
3. Declared size == partition size
4. SHA-256 do artefacto
5. Full backup (file exists)
6. Tipo de imagem coerente

## Bloqueios absolutos

persist, nvram, nvdata, nvcfg, tee1/tee2, lk/lk2, RPMB, Store 1.tf, frp (politics)

## This phase

HOST validation only — **zero** write in block devices.
