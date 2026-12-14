#
# Copyright (C) 2021 The Android Open Source Project
# Copyright (C) 2021 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#
# TokyoPro / TECTOY ON (5029Y) — reconstruído para header v2 / twrp-12.1
# Evidências: fastbootd inventory 2026-12-11 + recovery IvanIsOK 3.7.1
#

DEVICE_PATH := device/TCL/TokyoPro

ALLOW_MISSING_DEPENDENCIES := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a53
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Bootloader / platform
TARGET_BOOTLOADER_BOARD_NAME := MT6762
TARGET_NO_BOOTLOADER := true
TARGET_BOARD_PLATFORM := mt6765

# Assert
TARGET_OTA_ASSERT_DEVICE := TokyoPro,5029Y,TECTOY_5029Y,k62v1_64_bsp

# Display
TARGET_SCREEN_DENSITY := 320

# Kernel (prebuilt, boot header v2)
BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_RAMDISK_OFFSET := 0x11a88000
BOARD_KERNEL_TAGS_OFFSET := 0x07808000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 buildvariant=user JRD_VERSION_MARK_R4FAY0Y0CX00
BOARD_KERNEL_IMAGE_NAME := kernel
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# Prebuilt kernel/DTB/DTBO — disable generated DTB/DTBO rules (SebaUbuntu/IvanIsOK pattern)
TARGET_FORCE_PREBUILT_KERNEL := true
ifeq ($(TARGET_FORCE_PREBUILT_KERNEL),true)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
BOARD_INCLUDE_DTB_IN_BOOTIMG :=
BOARD_KERNEL_SEPARATED_DTBO :=
endif

BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOTIMG_HEADER_VERSION)

# Partitions (sizes from device fastbootd / scatter family)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Dynamic partitions (super size from fastboot: 0x11D800000)
BOARD_SUPER_PARTITION_SIZE := 4791992320
BOARD_SUPER_PARTITION_GROUPS := tcl_dynamic_partitions
BOARD_TCL_DYNAMIC_PARTITIONS_PARTITION_LIST := system vendor product odm
BOARD_TCL_DYNAMIC_PARTITIONS_SIZE := 4787798016

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
BOARD_USES_RECOVERY_AS_BOOT := false

# AVB (flags 3 disables verification for custom recovery images when flashing vbmeta)
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# FBE/KM identity MUST match stock Android 10 (v4FBP-0).
# Never use a fake PLATFORM_VERSION (e.g. 99.87.36): Trustonic upgradeKey
# binds keymaster_key_blob to recovery OS version; stock then fails
# enablefilecrypto (vold SIGABRT → boot-recovery).
PLATFORM_VERSION := 10
PLATFORM_SECURITY_PATCH := 2022-12-05
VENDOR_SECURITY_PATCH := 2022-12-05
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# L9.17.7: allow recovery→/data write rules needed for FBE+backup under enforcing.
# AOSP neverallow recovery↛data write is for stock recovery without FBE decrypt.
SELINUX_IGNORE_NEVERALLOWS := true

# TWRP
TW_THEME := portrait_hdpi
TW_EXTRA_LANGUAGES := false
TW_SCREEN_BLANK_ON_BOOT := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := false
TW_INCLUDE_LIBRESETPROP := false
TW_EXCLUDE_TWRPAPP := true
TW_EXCLUDE_SUPERSU := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_PYTHON := true
TW_EXCLUDE_BASH := true
TW_NO_SCREEN_BLANK := true
RECOVERY_SDCARD_ON_DATA := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TARGET_USES_MKE2FS := true
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_DEFAULT_BRIGHTNESS := 125
TW_MAX_BRIGHTNESS := 255
TW_CUSTOM_CPU_TEMP_PATH := /sys/devices/virtual/thermal/thermal_zone1/temp
TW_Y_OFFSET := 54
TW_H_OFFSET := -54
# 9.18.0: PLATFORM_VERSION=10 + persist upgraded KM blobs (FBE stock-safe).
# 9.17.9: MTP rescan after CE. 9.17.8: HIDL FBE + sdcard + keystore2 off + permissive.
# 9.17.7 enforcing bricked GUI — do not reintroduce setenforce.
# 9.17.10-exp: interim; do not ship (OS 99.87.36 contaminated key upgrades).
TW_DEVICE_VERSION := TokyoPro-level9.18.1-FULL-DEV
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
BOARD_USES_METADATA_PARTITION := true
# FBE: stock fstab.mt6765 usa fileencryption=aes-256-xts; prop filenames=aes-256-cts.
# Mantém string L6 comprovada (xts:cts:v2) + TW_USE_FSCRYPT_POLICY=2 até validação decrypt.
TW_USE_FSCRYPT_POLICY := 2
# Trustonic stock v4FBP-0 em recovery/root/vendor/ (seletivo) + ABI/HIDL L9.1.
# Start opt-in: setprop tokyopro.trustonic.start 1
# init.recovery.microtrust.rc no tree; teei_daemon NÃO empacotado (HW = Trustonic).
BOARD_SEPOLICY_DIRS += device/TCL/TokyoPro/sepolicy
TW_INCLUDE_RESETPROP := true


