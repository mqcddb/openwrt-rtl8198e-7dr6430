# OpenWrt 移植骨架：TP-Link TL-7DR6430（BE6430 / RTL8198E "Elnath"）

> 2026-12-24 更新：已把 [GPL-for-GP3000](https://github.com/jameywine/GPL-for-GP3000) 的 `rtl9607F` dtsi 真实寄存器与 TP-Link 128MB SPI-NAND 同族分区表整理进本工程，见 `ref/elnath-registers.md` 与板级 DTS。此前「无线全闭源、寄存器全靠私有 SDK」的判断已按网上新证据修正。

## 为什么主线没有

1. **架构不在同一条线上**：OpenWrt `target/linux/realtek` 是 MIPS 的 RTL838x/839x/930x/931x 交换机 SoC 平台；RTL8198E 是 ARMv8-A Cortex-A55 + 3×RISC-V PE 的 Elnath 系列，需要独立 target（ARCH:=aarch64），不是加一个 DTS 就能跑。
2. **SoC 支持尚未进主线**：OpenWrt 开发者 ElektromAn 在 [Cudy GP3000 帖](https://forum.openwrt.org/t/openwrt-support-for-cudy-gp3000/242746) 列出缺失驱动：`rtk,elnath-pinctrl`、`cortina,ca77xx-gpio`、`cortina,venus-pcie`、`cortina,ni-interface`、`realtek,elnath-usb3phy`；SerDes 参数属厂商 hack，上游主线评审周期至少一年。但 GPL 源码已公开且全 GPL，可直接移植。
3. **7DR6430 的 Wi-Fi 7 驱动是最大缺口**：5G 为 RTL8934TR（Wi-Fi 7 4×4），2.4G 为 RTL8192XBR。同 SoC 的 Aidata WR854GVR（[Zyxel AOT-5221Zy 开发帖](https://forum.openwrt.org/t/support-for-zyxel-aot-5221zy-realtek-rtl9607f-cortina-ca8277c-gpon-ont/252848) 中 `retake` 的实测）已跑通 Wi-Fi 6（RTL8852CE + RTL8192XBE + PE1/L3FE 卸载），但 RTL8934TR 无公开驱动/固件证据，需从原厂固件提取或适配 `rtw89`/Realtek 源。
4. **启动链与分区私有**：bootrom → `elnath_spi_nand_loader` → U-Boot → UBI，固件带校验，原厂 Web/OTA 不接受第三方镜像；必须 TTL 进 bootloader 用 tftp 烧写（U-Boot 未锁 SecureBoot，同族实测允许 RAM boot）。

## 可直接复用的网上成果

- [jameywine/GPL-for-GP3000](https://github.com/jameywine/GPL-for-GP3000)：RTL9607F / CA8277C "Taurus" 0x6706（kernel 5.10）完整 GPL，含 `rtl9607F-soc-clks.dtsi`、`rtl9607F-soc_asic.dtsi`、`rtl9607F-soc_fpga_v8.dtsi`、`rtl9607F-spinand.dtsi` 及 pinctrl/gpio/PCIe/NI/USB 驱动。
- [AKoo7/openwrt `aot5221zy-rfc`](https://github.com/AKoo7/openwrt/tree/aot5221zy-rfc)：基于 `alphaonex86/openwrt` 的 `realtek-elnath` target，kernel 6.18，已通 SPI-NAND/UBI、串口、DSA 4×LAN、LuCI、GPON/PPPoE、软件 flow offload；`retake` 在此基础上补齐 Elnath 0x6900 的 HW-NAT/L3FE、GPHY phylink、Wi-Fi 6 与 MAC 读取。
- [TP-Link Archer AX10/AX1500 V3 开发帖](https://forum.openwrt.org/t/tp-link-archer-ax10-ax1500-v3-realtek-rtl9607c-development-thread/254845)：同厂 128MB ESMT F50L1G41LB SPI-NAND 8 分区表与 `tp_data` 校准结构。
- 本工程 `ref/elnath-registers.md`：上述资料的寄存器/分区速查与差异说明。

## 能编写什么 / 缺什么

可编写：新 target 骨架、内核配置、DTS（**大部分寄存器已填入真实值**）、network/upgrade 脚本、U-Boot tftp 烧写与备份流程、把 GPL-GP3000 / `realtek-elnath` 驱动接进 OpenWrt 的补丁。

仍需实测或从设备取证补齐：

- **中断号**：GPL-GP3000 dtsi 中的 `interrupts = <GIC_SPI ...>` 在网页抓取时丢失，见 `ref/elnath-registers.md` 补齐步骤（板级 DTS 当前 `<0 0 4>` 为编译占位）。
- **Elnath NI/PE 寄存器偏移**：Taurus 0x6706 与 Elnath 0x6900 的 QM 表、NI_HV/MCE、ARB 表偏移不同。
- **7DR6430 板级差异**：精确分区表（已按 Archer AX10 V3 填入同族基准）、LED/GPIO/复位映射、2.5G PHY（RTL8221B）配置。
- **RTL8934TR Wi-Fi 7 驱动与固件 blob**：从原厂固件备份提取，或适配开源驱动。
- 取证渠道：TTL 串口 bootlog（开机全程）、`cat /proc/mtd`、`uboot` 下 `mtd list` / `printenv`、UBI 卷表、TP-Link GPL 发布包（可向 GPL@tp-link.com 索取，[GPL Code Center](https://www.tp-link.com/us/support/gpl-code/) 未列 7DR6430）、原厂固件备份。

## 移植阶段与验收

| 阶段 | 目标 | 验收标准 |
|---|---|---|
| 0 | 接 TTL（3.3V，115200 优先），保存 bootlog，备份整片 NAND + 原厂固件 | 有 `printenv`、`mtd list`、启动日志全文、`nanddump` 镜像 |
| 1 | 基于 `realtek-elnath` target 补齐中断号与时钟，串口跑通 | 内核控制台输出 `Linux version ...` 到 shell |
| 2 | SPI NAND + UBI + `cortina,ni-interface` / DSA / GPHY | 挂载 rootfs、LAN 口 link up、DHCP 拿到地址；HW-NAT/L3FE 参照 `retake` 的偏移表 |
| 3 | 移植无线：优先复用已验证的 Wi-Fi 6 路径，攻克 RTL8934TR 5G | `iw dev` 看到 wlan0/wlan1，5G 能 association |
| 4 | sysupgrade / 恢复原厂 | `sysupgrade` 刷入后重启不砖，保留 `tp_data` 与回滚镜像 |

## 构建

```sh
# 将本目录内容复制到 OpenWrt 源码树的对应位置（见各文件头部路径）
cp -a openwrt-rtl8198e/. /path/to/openwrt/target/linux/rtl8198e/
cd /path/to/openwrt
make menuconfig      # Target System -> Realtek RTL8198E, Target Profile -> TP-Link TL-7DR6430
make -j$(nproc) V=s
```

板级 DTS 中大部分寄存器已为 GPL-GP3000 真实值；`interrupts = <0 0 4>`、分区表、NI/PE 偏移仍须按阶段 0 实测值核对后再编译烧写。
