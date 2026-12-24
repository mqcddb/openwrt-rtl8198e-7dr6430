# 路径: target/linux/rtl8198e/Makefile
include $(TOPDIR)/rules.mk

ARCH:=aarch64
BOARD:=rtl8198e
BOARDNAME:=Realtek RTL8198E (Elnath)
CPU_TYPE:=cortex-a55
FEATURES:=squashfs nand fpu
KERNEL_PATCHVER:=6.12
KERNELNAME:=Image dtbs

include $(INCLUDE_DIR)/target.mk

DEFAULT_PACKAGES += \
	base-files \
	busybox \
	dropbear \
	iptables-nft \
	kmod-nand \
	kmod-usb-core \
	uboot-envtools

$(eval $(call BuildTarget))
