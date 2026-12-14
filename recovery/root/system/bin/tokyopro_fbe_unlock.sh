#!/system/bin/sh
# RO-TEE session: FBE unlock intentionally disabled (no CE/DE unwrap, no upgradeKey).
echo "tokyopro_fbe_unlock: REFUSED (RO-TEE session — no FBE unlock)"
setprop tokyopro.fbe.unlock 0
setprop tokyopro.fbe.refused 1
exit 1
