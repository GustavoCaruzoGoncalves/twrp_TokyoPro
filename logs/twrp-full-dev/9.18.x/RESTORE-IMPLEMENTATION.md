# RESTORE-IMPLEMENTATION — 9.18.x

## Validação prévia obrigatória

Antes de qualquer escrita (futuro HW):

1. Device match (`TokyoPro` / `TECTOY_5029Y`)
2. Partition name allowlist
3. Declared size == partition size
4. SHA-256 do artefacto
5. Backup completo (ficheiro existe)
6. Tipo de imagem coerente

## Bloqueios absolutos

persist, nvram, nvdata, nvcfg, tee1/tee2, lk/lk2, RPMB, Store_1.tf, frp (política)

## Esta fase

Apenas validação HOST — **zero** writes em block devices.
