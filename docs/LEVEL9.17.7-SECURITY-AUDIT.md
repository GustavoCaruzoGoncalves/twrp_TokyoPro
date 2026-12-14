# Level 9.17.7 — Security audit (estático)

| Check | Resultado | Nota |
|-------|-----------|------|
| Baseline 9.17.6 preservada | **PASS** | SHA inalterado |
| Sem flash nesta etapa | **PASS** | |
| Sem wipe userdata/metadata/persist | **PASS** | |
| Sem escrita RPMB manual | **PASS** | |
| Sem alteração de credenciais | **PASS** | |
| Sem `allow * * *` | **PASS** | política mínima em `tokyopro_fbe.te` |
| `permissive recovery` removido | **PASS** | |
| Domínios auxiliares ainda permissive | **WARN** | init/adbd/logd/ueventd/fastbootd/postinstall — herança TWRP |
| `SELINUX_IGNORE_NEVERALLOWS` | **WARN** | necessário vs neverallow AOSP recovery↛data; documentado |
| keystore2 desabilitado | **PASS** (ramdisk) | Alt B |
| upgradeKey não reescreve blob em disco | **PASS** | `de_hidl_unwrap` usa blob em memória |
| CE com credencial | **NOT TESTED** | |
| Enforcing + FBE em HW | **NOT TESTED** | sem flash |
