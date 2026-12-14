# Level 9.17.7 — Security audit (static)

| Check | Result | Nota |
|-------|-----------|------|
| Baseline 917.6 preserved. | **PASS** | SHA inalterado |
| Sem flash nesta etapa | **PASS** | |
| Sem wipe userdata/metadata/persist | **PASS** | |
| No Writing Manual RPMB | **PASS** | |
| No change in credentials | **PASS** | |
| Sem `allow * * *` | **PASS** | minimum policy in `tokyopro fbe. te` |
| `permissive recovery` removido | **PASS** | |
| Auxiliary areas still permissive | **WARN** | Init/adbd/logd/ueventd/fastbootd/postinstall — TWRP inheritance |
| `SELINUX_IGNORE_NEVERALLOWS` | **WARN** | required vs. nevarallow AOSP recovery |
| keystore2 desabilitado | **PASS** (ramdisk) | Alt B |
| upgradeKey does not rewrite disk blob | **PASS** | `de hidl unwrap` uses blob in memory |
| CE com credencial | **NOT TESTED** | |
| Enforcing + FBE em HW | **NOT TESTED** | sem flash |
