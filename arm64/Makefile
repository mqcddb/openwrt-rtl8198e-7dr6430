# 路径: target/linux/rtl8198e/arm64/Makefile
include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG:=linux
PKG_VERSION:=$(LINUX_VERSION)
PKG_RELEASE:=1

include $(INCLUDE_DIR)/kernel-defaults.mk

define Kernel/Prepare/Default
	$(call Kernel/Prepare)
endef

define Kernel/Configure/Default
	$(call Kernel/Configure)
	# TODO: 从 Realtek uSDK 打入 arch/arm64/boot/dts/realtek/elnath.dtsi
	#       以及 drivers/net/ethernet/realtek/ 下的私有 GMAC/switch 驱动
endef

define Kernel/CompileImage/Default
	$(call Kernel/CompileImage)
endef

$(eval $(call KernelBuild))
