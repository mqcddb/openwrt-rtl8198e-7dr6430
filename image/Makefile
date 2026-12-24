# 路径: target/linux/rtl8198e/image/Makefile
include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/image.mk

# NAND 参数已按 TP-Link 同族 128MB SPI-NAND 填入（2K 页 / 64B OOB / 128KiB 擦除块）
# 见 ref/elnath-registers.md；7DR6430 须以阶段 0 的 mtd list / bootlog 复核
define Device/Default
  PROFILES := Default
  KERNEL := kernel-bin | append-dtb
  IMAGES := sysupgrade.bin
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  SUBPAGESIZE := 2048
  VIDT_HDR_ALIGNMENT := 4096
  MTD_SIZE := 131072k
  IMAGE/sysupgrade.bin := append-ubi | check-size
endef

define Device/tplink_7dr6430
  DEVICE_VENDOR := TP-Link
  DEVICE_MODEL := TL-7DR6430
  DEVICE_ALT0_VENDOR := TP-Link
  DEVICE_ALT0_MODEL := BE6430
  DEVICE_DTS := realtek/rtl8198e-7dr6430
  # 无线驱动需从 GPL/原厂固件移植（RTL8934TR Wi-Fi 7 5G + RTL8192XBR 2.4G），
  # 在驱动包可用前不要引用不存在的 kmod 名，否则构建失败
endef
TARGET_DEVICES += tplink_7dr6430

$(eval $(call BuildImage))
