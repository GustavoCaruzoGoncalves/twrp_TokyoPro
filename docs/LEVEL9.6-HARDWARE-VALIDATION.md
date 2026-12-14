# Level 9.6 — Hardware validation

## Classification

| Classe | Result |
|--------|-----------|
| **A. Recovery** | **PASS** — boot, UI version, `fts ts`, ADB, MTP `mtp,adb`, fstab, mapper |
| **B. Persist** | **PASS** — `mmcblk0p22` RO in `/mnt/vendor/persist`, Store/auth intact, gate=1 |
| **C. Trustonic** | ** Partial FAIL** — starts after persist; `mobicore` goes up via init; then TEE HALT + loop rest |
| **D. TEE** | **FAIL** — `Mounting partition 1...` → timeout MCP → **TEE HALTED**; without classic res 32/8/4 |
| **E. Keymaster** | **FAIL** — `keymaster ver=4.x` (VINTF); process/HIDL/session**not proven** |
| **F. RPMB / FBE** | RPMB: timeout/`result(11)`/`(15)`; FBE: `fscrypt ...` fail ×3 — pending |

## Smoke

- Version: `3.1 12-TokyoPro-level9.6-exp`
- Modelo: `TECTOY_5029Y` / serial `EYDYTOAQAYLROBWO`
- Touch: `fts_ts`
- Persist props: `ready=1` source=`/dev/block/mmcblk0p22` opts=`ro,ext4`

## Preservation

- Single recording: `recovery`
- Persist: read only; write probe → EROFS; no chmod/chown/file change
- Without RPMB; userdata/metadata untouched
- L9.6 permanece instalado

## Conclusion

The two environment changes (persist RO + start via init) They work. The TEE **not** becomes operational: with real RO persist the SWd locks (`TEE HALTED`) instead of the sequence L9.5 `res 32→4`. Next milestone: analyze “Mounting partition 1” / need for writing vs hang driver `0705*`, and fix bootstrap race (`start svc` 1s) without opening RW without authorization.
