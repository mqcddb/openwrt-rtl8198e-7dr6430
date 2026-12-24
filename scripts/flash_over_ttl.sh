#!/bin/sh
# 通过串口 + U-Boot tftp 烧写；仅在已备份原厂 NAND 后使用
# 占位：TARGET_BOARD_IP / TFTP_SERVER_IP / IMAGE_FILE / LOADER_FILE / ENV_FILE
# U-Boot 命令名 upb / upe / updev 来自 Realtek uSDK 惯例，须以 7DR6430 的 printenv 为准
set -eu

TFTP_SERVER_IP="${TFTP_SERVER_IP:-192.168.1.7}"
TARGET_BOARD_IP="${TARGET_BOARD_IP:-192.168.1.1}"
LOADER_FILE="${LOADER_FILE:-elnath_spi_nand_loader.img}"
ENV_FILE="${ENV_FILE:-uboot-env-elnath_demo.bin}"
IMAGE_FILE="${IMAGE_FILE:-openwrt-rtl8198e-tplink_7dr6430-sysupgrade.bin}"

echo "1) 串口连接 3.3V TTL，进入 U-Boot 命令行"
echo "2) 先备份原厂 NAND 与环境变量，例如："
echo "   nand dump 0 /backup/full_nand.bin   # 按实际 U-Boot 命令调整"
echo "3) 设置网络：setenv ipaddr ${TARGET_BOARD_IP}; setenv serverip ${TFTP_SERVER_IP}"
echo "4) 烧 bootloader / env（仅需要解锁或救砖时）："
echo "   tftp 0x18000000 ${LOADER_FILE}; ... # 或 run upb（以 printenv 为准）"
echo "   tftp 0x18000000 ${ENV_FILE}; ...    # 或 run upe（以 printenv 为准）"
echo "5) 烧 UBI 固件："
echo "   tftp 0x18000000 ${IMAGE_FILE}; ...  # 或 run updev（以 printenv 为准）"
echo "6) reset"
