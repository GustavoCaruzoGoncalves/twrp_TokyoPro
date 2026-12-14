# Level 917.7 — Boot sequence

```
LK → recovery kernel
  → init (early-init)
       setprop tokyopro.keystore2=0
       setprop tokyopro.selinux.target=enforcing
  → init (init)
       write /sys/fs/selinux/enforce 1
       Trustonic RC import; level 9.17.7-exp
  → fs / post-fs
       tokyopro_tee_controller (persist RW → AuthToken → mobicore → tee → KM)
  → recovery GUI thread
       wait tokyopro.trustonic.bootstrapped + tee.km=1
       [keystore2==0] → tokyopro_fbe_unlock.sh  (sem 3× Decrypt_DE)
            de_hidl_unwrap DE/CE
            mount --bind /data/media/0 /sdcard
       Bind_Mount TWRP
  → Ready IU + internal storage visible in /sdcard
```

## What was removed from the critical path

- Up to 3 'Decrypt DE' attempts with 20s timeout (~20–40s delay)
- Auto start of 'keystore2'
