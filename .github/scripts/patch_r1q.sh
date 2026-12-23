#!/bin/bash
set -e
DT="$1"

# Point omni product files at twrp
sed -i 's|vendor/omni|vendor/twrp|g' "$DT"/*.mk

# ---- BoardConfig.mk fixes ----
cat >> "$DT/BoardConfig.mk" << 'EOF'

# ===== r1q live patches (ANI-DeviceTree-Forge) =====
TARGET_BOARD_PLATFORM := sm7150
TARGET_BOOTLOADER_BOARD_NAME := sdmmagpie

# Boot partition is 64 MB on this device (not 82 MB)
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864

# AVB off for custom ROM recovery
BOARD_AVB_ENABLE := false

# Brightness (confirmed working path on A80)
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 128

# Recovery UI
TARGET_RECOVERY_PIXEL_FORMAT := "BGRA_8888"
TW_INCLUDE_LOGICAL := false
TW_SKIP_COMPATIBILITY_CHECK := true
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_FUSE_EXFAT := true
RECOVERY_SDCARD_ON_DATA := true

# Encryption: FBE v2 (must match crDroid fstab)
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
TW_FORCE_KEYMASTER_VER := 4

# OrangeFox
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_USE_MAGISKBOOT := 1
OF_USE_MAGISKBOOT_FOR_ALL_PATCHES := 1
OF_DISABLE_VERITY := 1
OF_PATCH_AVB20 := 1
OF_SUPPORT_ALL_BLOCK_DEVICES := 1
OF_FORCE_DATA_FORMAT_F2FS := 1
EOF

# ---- recovery.fstab ----
# Rewrite cleanly to match crDroid's /vendor/etc/fstab.qcom
cat > "$DT/recovery.fstab" << 'EOF'
# Samsung Galaxy A80 (r1q) — OrangeFox recovery fstab

/dev/block/by-name/system     /system      ext4   ro,barrier=1,discard    wait
/dev/block/by-name/vendor     /vendor      ext4   ro,barrier=1,discard    wait
/dev/block/by-name/product    /product     ext4   ro,barrier=1,discard    wait

/dev/block/by-name/boot       /boot        emmc   defaults                recoveryonly
/dev/block/by-name/recovery   /recovery    emmc   defaults                recoveryonly
/dev/block/by-name/dtbo       /dtbo        emmc   defaults                recoveryonly
/dev/block/by-name/vbmeta     /vbmeta      emmc   defaults                recoveryonly

/dev/block/by-name/cache      /cache       ext4   noatime,nosuid,nodev,discard,journal_checksum,data=ordered   wait,check
/dev/block/by-name/userdata   /data        f2fs   noatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678,inlinecrypt   latemount,wait,check,fileencryption=aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized,metadata_encryption=aes-256-xts,keydirectory=/metadata/vold/metadata_encryption,quota,reservedsize=128M
/dev/block/by-name/userdata   /data        ext4   noatime,nosuid,nodev,discard,usrquota,grpquota,inlinecrypt   latemount,wait,check,fileencryption=aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized,metadata_encryption=aes-256-xts,keydirectory=/metadata/vold/metadata_encryption,quota,reservedsize=128M

/dev/block/by-name/omr        /metadata    ext4   noatime,nosuid,nodev,discard,journal_checksum,data=ordered,errors=panic   wait,check
/dev/block/by-name/persist    /persist     ext4   noatime,nosuid,nodev,discard,journal_checksum,data=ordered   wait,check
/dev/block/by-name/efs        /efs         ext4   noatime,nosuid,nodev,discard,journal_checksum,data=ordered   wait,check
/dev/block/by-name/sec_efs    /sec_efs     ext4   noatime,nosuid,nodev,discard,journal_checksum,data=ordered   wait,check
/dev/block/by-name/misc       /misc        emmc   defaults                defaults
/dev/block/by-name/modem      /vendor/firmware-modem   vfat   ro,shortname=lower,uid=0,gid=1000,dmask=227,fmask=337   wait
/dev/block/by-name/apnhlos    /vendor/firmware_mnt     vfat   ro,shortname=lower,uid=0,gid=1000,dmask=227,fmask=337   wait
/dev/block/by-name/dsp        /vendor/dsp  ext4   ro,nosuid,nodev,barrier=1   wait

/devices/platform/soc/8804000.sdhci/mmc_host*                          /external_sd   auto   defaults   voldmanaged=sdcard:auto
/devices/platform/soc/a600000.ssusb/a600000.dwc3/xhci-hcd.0.auto*      /usb_otg       auto   defaults   voldmanaged=usb:auto
EOF

# ---- AndroidProducts.mk → use fox_r1q-eng ----
if [ -f "$DT/fox_r1q.mk" ]; then
  cat > "$DT/AndroidProducts.mk" << 'EOF'
PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/fox_r1q.mk

COMMON_LUNCH_CHOICES := \
    fox_r1q-user \
    fox_r1q-userdebug \
    fox_r1q-eng
EOF
fi