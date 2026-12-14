#
# SPDX-License-Identifier: Apache-2.0
#
# Product makefile for TWRP (twrp-12.1 / minimal AOSP manifest).
# Mantém o nome omni_TokyoPro por compatibilidade com lunch histórico.
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

$(call inherit-product, device/TCL/TokyoPro/device.mk)

# Common TWRP product config (present on twrp-12.1 tree)
$(call inherit-product-if-exists, vendor/twrp/config/common.mk)
$(call inherit-product-if-exists, vendor/omni/config/common.mk)

PRODUCT_DEVICE := TokyoPro
PRODUCT_NAME := omni_TokyoPro
PRODUCT_BRAND := TECTOY
PRODUCT_MODEL := TECTOY_5029Y
PRODUCT_MANUFACTURER := TCL

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="TECTOY_5029Y-user 10 QP1A.190711.020 v4FBP-0 release-keys"

BUILD_FINGERPRINT := TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys
