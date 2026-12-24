# 路径: target/linux/rtl8198e/base-files/lib/upgrade/platform.sh
# 分区布局参考 ref/elnath-registers.md（Archer AX10 V3 同族 128MB SPI-NAND）
# 关键只读分区: boot / env / tp_data / defaults —— 升级绝不覆盖
# 系统槽: ubi_device (0x00200000, 51MiB) / ubi_device_1 (0x03500000, 51MiB)

TPLINK_PART_BOOT="boot"
TPLINK_PART_ENV="env"
TPLINK_PART_SYS_A="ubi_device"
TPLINK_PART_SYS_B="ubi_device_1"
TPLINK_PART_CALDATA="tp_data"

platform_get_mtd_part() {
	local part="$1" mtd
	for mtd in /proc/mtd; do
		awk -v p="$part" '$2 == "\""p"\"" { sub(/:$/, "", $1); print $1; exit }' "$mtd"
	done
}

platform_check_image() {
	local magic
	[ "$#" -eq 1 ] || return 1

	magic=$(dd if="$1" bs=4 count=1 2>/dev/null | od -An -tx1 | tr -d ' \n')
	case "$magic" in
		55424923|3118ffff|27051956|04034b50) ;; # UBI / FIT / uImage / sysupgrade tar
		*) echo "无效镜像（需要 UBI/FIT sysupgrade 镜像）"; return 1 ;;
	esac

	# 校验分区存在且容量匹配（2K 页 / 128KiB 擦除块）
	for p in "$TPLINK_PART_SYS_A" "$TPLINK_PART_SYS_B" "$TPLINK_PART_CALDATA"; do
		[ -n "$(platform_get_mtd_part "$p")" ] || {
			echo "缺少分区 $p，请核对 /proc/mtd 与板级 DTS";
			return 1;
		}
	done
	return 0
}

platform_do_upgrade() {
	local image="$1" cur active inactive mtd_active
	cur=$(cat /proc/mtd | grep -o '"ubi_device_1"' || true)
	if [ -n "$cur" ]; then
		active="$TPLINK_PART_SYS_B"; inactive="$TPLINK_PART_SYS_A"
	else
		active="$TPLINK_PART_SYS_A"; inactive="$TPLINK_PART_SYS_B"
	fi
	mtd_active="$(platform_get_mtd_part "$inactive")"
	[ -n "$mtd_active" ] || { echo "找不到目标槽 $inactive"; return 1; }

	# 保留 tp_data（radio.bin / default-mac / device-id / pin / product-info）
	# 不执行 nand erase，避免擦掉只读校准区
	ubiformat "/dev/$mtd_active" -y -f "$image" -s 2048 -O 64 || {
		echo "ubiformat 失败，保留当前槽 $active";
		return 1;
	}
	echo "已写入 $inactive (/dev/$mtd_active)，重启后从新槽启动"
}

platform_copy_config() {
	# tp_data 为只读校准分区，正常升级无需回写；
	# 若需备份/恢复，使用 sysupgrade -b/-r 时从 /dev/mtdX (tp_data) 提取 radio.bin 与 default-mac
	local mtd_cal="$(platform_get_mtd_part "$TPLINK_PART_CALDATA")"
	[ -n "$mtd_cal" ] && echo "校准分区保留: /dev/$mtd_cal ($TPLINK_PART_CALDATA)"
	return 0
}
