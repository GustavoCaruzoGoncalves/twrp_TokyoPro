# Level 9.5 — Next technical steps

## Next milestone (L9.6 — environmental correction, still controlled)

* *Objective:** make Trustonic see the same persist/auth as Android stock, with daemon**stable**, **without**wipe and **no playing other partitions than necessary for mount.

### Recommended corrections (by priority)

1. **Montar `persist` (`by-name/persist`) em `/mnt/vendor/persist` antes de iniciar MobiCore**  
   - Alinhar com stock (`mcRegistry` + `backup/authtokcont`).  
   - Prefer to validate first with observation; mount RW implies the daemon being able to update `Store 1.tf` (normal in stock) — get explicit OK before.

2. **Abandon oneshot aggregator as unique lifecycle**
   - Up `mobicore` / tee / teeregistry / keymaster / gatekeeper as init services **non-oneshot** (or oneshot only from the wrapper that does ‘exec’ without killing children).
   - Avoid double-start `on fs` + `on post-fs` to kill the first generation.

3. **Keep `MC AUTH TOKEN PATH=/mnt/vendor/persist/backup`** only after the actual mount.

4. * *Revalidate timeline:** expect disappearance of res 32; then check open session KM = 0; only then FBE/`fscrypt`.

5. **Prove HIDL** with minimal tool (or logcat `registerAsService`) — only after TEE session OK.

### What NOT to do in L9.6 premature

- Do not flash “only to see” without persist/lifecycle correction.
- Do not copy stock mass libraries (already MATCH).
- Do not shut down SELinux globally (already permissive).
- Not chmod 777 indiscriminate.
- No write/provision RPMB.
- Do not overwrite L9.4 artifacts; generate **new**img `LEVEL9.6-exp` if/when build is authorized.

### Confirmation/discard tests

| Hypothesis | Teste |
|----------|-------|
| Persist tmpfs causa res 32 | Boot with mounted persist; compare dmesg |
| Oneshot mata daemon | Long-running services; ‘ps’ stable >60s without adb rest |
| ABI | Already Discarded (MATCH) |
| HIDL | GetService client after OK session |

## Success criteria for the next milestone

- `mcDriverDaemon` remains stable.
- No `daemon not connected' in normal operation.
- Open session KM ≠ res 4/32 (idealmente 0).
- Evidence of registered HAL ** or** documented explanation if FBE still fails for another reason.
- Preservation: recovery-only flash if built; userdata/metadata/RPMB untouched.
