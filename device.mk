#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/TCL/TokyoPro

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd

# Health
PRODUCT_PACKAGES += \
    android.hardware.health@2.1-impl \
    android.hardware.health@2.1-service

# L9.17.6: KM HIDL probe + DE unwrap via HIDL (bypass broken keystore2)
PRODUCT_PACKAGES += \
    km_hidl_probe \
    de_hidl_unwrap

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
