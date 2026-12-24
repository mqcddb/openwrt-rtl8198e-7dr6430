# RTL9607F / RTL8198E (Elnath) 寄存器与分区速查

本文件把网上可核实的 GPL 源码与同平台实测资料整理成工程可用数据，供 `files/arch/arm64/boot/dts/realtek/rtl8198e-7dr6430.dts` 引用。

## 来源

| 代号 | 资料 | 芯片 / 说明 |
|---|---|---|
| GPL-GP3000 | https://github.com/jameywine/GPL-for-GP3000/tree/main/linux-5.10.x/arch/arm64/boot/dts/realtek | Cudy GP3000，RTL9607F / CA8277C "Taurus" (JTAG ID 0x6706)，kernel 5.10 |
| GPL-clks | https://raw.githubusercontent.com/jameywine/GPL-for-GP3000/main/linux-5.10.x/arch/arm64/boot/dts/realtek/rtl9607F-soc-clks.dtsi | SoC 时钟树，`realtek,rtl9607f-soc-clks`，寄存器基址 0xf4320000 大小 0x280 |
| GPL-asic | https://raw.githubusercontent.com/jameywine/GPL-for-GP3000/main/linux-5.10.x/arch/arm64/boot/dts/realtek/rtl9607F-soc_asic.dtsi | 全芯片寄存器定义（下面表格主来源） |
| GPL-spinand | https://raw.githubusercontent.com/jameywine/GPL-for-GP3000/main/linux-5.10.x/arch/arm64/boot/dts/realtek/rtl9607F-spinand.dtsi | `qspi: sf-ctrl@f4324000`，`cortina,ca-qspi` |
| GPL-fpga-v8 | https://raw.githubusercontent.com/jameywine/GPL-for-GP3000/main/linux-5.10.x/arch/arm64/boot/dts/realtek/rtl9607F-soc_fpga_v8.dtsi | FPGA v8 变体，含 PE0/1/2 保留内存 |
| GPL-board | https://github.com/jameywine/GPL-for-GP3000/tree/main/vendors/Realtek/luna/conf510/9607F_demo_Board_8832c_8192xb_2efem_RFE54_RTC-WFO | 板级配置目录；注意 GPL-GP3000 中**没有** GP3000 板级 DTS，只有 ASIC DTS |
| AX10V3 | https://forum.openwrt.org/t/tp-link-archer-ax10-ax1500-v3-realtek-rtl9607c-development-thread/254845 | TP-Link Archer AX10 V3，RTL9607Cv2 + 128MB ESMT F50L1G41LB，8 分区表来源 |
| Elnath-DEV | https://forum.openwrt.org/t/support-for-zyxel-aot-5221zy-realtek-rtl9607f-cortina-ca8277c-gpon-ont/252848 | `AKoo7/openwrt: aot5221zy-rfc` 与 `retake` 的 Aidata WR854GVR (Elnath 0x6900) 进展 |

## 时钟与 CPU

- `soc_clks`: `realtek,rtl9607f-soc-clks` @ `0xf4320000`, size `0x280`
- 外部参考晶振 25MHz / 40MHz，由 `GLOBAL_STRAP` (0xf43200b4) 判定；`pll_ref_clk` → `pll_cpll_clk` → `mux_cpu_clk` → `div_cortex_clk` → `cpu_daemon_clk`
- `apb_pclk`: 固定 125000000 Hz（rtl9607F-soc_asic.dtsi；fpga_v8 变体为 25MHz）
- CPU: 2× Cortex-A55，1.2GHz，`reg = <0x0 0x0>` / `<0x0 0x100>`，`enable-method = "psci"`，`arm,psci-0.2` method="smc"
- 3× RISC-V PE 保留内存：`pe0 @0x0e400000`、`pe1 @0x0e800000`、`pe2 @0x0ec00000`，各 4MB
- DDR 保留区：coherent `@0x0bc48000` size `0x20000`；noncache `@0x09000000` size `0x014d4000`
- BL31 保留区：`@0x0ffe0000` size `0x20000`（无 TEE 时）

## 寄存器地址表（GPL-GP3000 实测值）

| 外设 | 基址 | 长度 | compatible / 备注 |
|---|---|---|---|
| GIC v3 Distributor | 0x00000004f8000000 | 0x10000 | `arm,gic-v3` |
| GIC v3 Redistributor | 0x00000004f8040000 | 0x80000 | `#redistributor-regions = <1>` |
| SoC 时钟/复位/strap | 0xf4320000 | 0x280 | `realtek,rtl9607f-soc-clks`；内含 JTAG_ID 0xf4320000、CPLLDIV 0xf4320230、STRAP 0xf43200b4 |
| Thermal | 0xf4320294 | 0x10 | `cortina,thermal-sensor`，tms-reg-a 0x07f80000 / b 0x00374000 |
| Block reset | 0xf43200a0 | 0x04 | `cortina,rst-mgr` (GLOBAL_BLOCK_RESET) |
| Ext reset | 0xf43200a4 | 0x04 | `cortina,rst-mgr` |
| PON reset | 0xf432009c | 0x04 | `cortina,rst-mgr` |
| DPHY reset | 0xf43200a8 | 0x04 | `cortina,rst-mgr` |
| OTP | 0xfff80300 | 0x100 | `cortina,cortina-otp`，ngroups=256；uuid@0xb4、hvsid@0xb8、phy_param@0xc0、phy_patch@0xc4、calib@0xd4 |
| Per-ICT | 0xf4329004 | 0x10 | `realtek,elnath-per-ictl` |
| NE-ICT | 0xf4320194 | 0x10 | `cortina,per-ictl` |
| DMA LSO ICT | 0xf7001e00 | 0x08 | `cortina,per-ictl` |
| DMA SSP ICT0 | 0xf7001e08 | 0x08 | `cortina,per-ictl` |
| Pinctrl | 0xf4320428 + 0xf4320130 | 0x0c + 0x14 | `rtk,elnath-pinctrl` |
| GPIO | 0xf4329300 + 0xf4320130 | 0xb4 + 0x14 | `cortina,ca77xx-gpio`，5 bank：16/17/12/25/17 = 87 GPIO |
| UART0 (console) | 0xf43291c0 | 0x30 | `cortina,serial`，clocks=<&apb_pclk> |
| UART1 | 0xf43291f0 | 0x30 | `cortina,serial` |
| UART2 (HS) | 0xf4329800 | 0x40 | `ns16550a`，clock-frequency=100000000，reg-shift=2，reg-io-width=4 |
| QSPI / SPI-NAND | 0x00000004f4324000 | 0x50 | `cortina,ca-qspi`，reg-names="qspi-base" |
| SPI0 | 0xf43290e8 | 0x40 | `realtek,rtl_v2-spi`, `cortina,ca77xx-spi` |
| I2C0 / I2C1 | 0xf4329170 / 0xf4329198 | 0x28 | `cortina,ca77xx-i2c` |
| NI 以太网引擎 | 0x00000004f4300000 | 0x10000 | `cortina,ni-interface`；MDIO 0x4f4329128、XRAM 0xf4500000、GPHY wrapper 0x4f4700000、SDS 0x4f4330000、FBM 0x90300800..0x90300b00 |
| Switchdev | — | — | `realtek,switchdev`，port0→eth0.2，port7→nas0 |
| WDT | 0xf432902c + 0xf43200c8 + 0xf43203c8 | 0x30 + 4 + 4 | `cortina,wdt`，delay-reset=134ms |
| PCIe0 (2 lanes) | 0xf4325000 | 0x400 | `cortina,venus-pcie`，DBI 0xa0000000 / config 0xa0001000 / IATU 0xa0300000 / serdes 0xf4333000 |
| PCIe1 (禁用) | 0xf4326000 | 0x400 | `cortina,venus-pcie` |
| PCIe2 (1 lane) | 0xf4327000 | 0x400 | `cortina,venus-pcie`，DBI 0xc0000000 / config 0xc0001000 / IATU 0xc0300000 / serdes 0xf4337000 |
| USB2 PHY | 0xf432b020 | 0x18 | `realtek,elnath-usb2phy`，portmask=0x3 |
| USB3 PHY | 0xf432b000 | 0x20 | `realtek,elnath-usb3phy`，phymask=0x2，u3ext 0xf432b04c |
| USB3 xHCI | 0xf0200000 | 0x80000 | `snps,dwc3` |
| Crypto | 0x90500000 | 0x1d00 | `realtek,8277c-crypto` |
| TRNG | 0x90600200 | 0x68 | `realtek,trng` |
| LDMA ch0 / ch1 | 0x90301200 / 0x90301240 | 0x40 | `cortina,adma`，Global 0x90301000，IRQ MUX 0x90301600，AXIM2 0x903011a0 |
| VSFC | 0xf43202a8 | 0x4c | `realtek,vsfc` |
| HW LED ctrl | 0xf43201ec | 0x44 | `realtek,rtk_port-leds`，num-ports=4 |

## Taurus (RTL9607F, 0x6706) → Elnath (RTL8198E, 0x6900) 差异

`retake` 在 Aidata WR854GVR（真正 Elnath 0x6900，与 7DR6430 同 SoC）移植时确认：
- 基础外设（UART、GPIO、pinctrl、QSPI、PCIe、WDT、OTP、USB）寄存器布局一致，可直接复用上表。
- 网络引擎大部分相同，但 **QM 表、NI_HV/MCE、ARB 表等寄存器偏移有变动**；`ethernet@cortina,ni-interface` 的 reg 列表、中断号、HW-NAT/L3FE 配置必须以 Elnath 实测/GPL 为准。
- 已验证可用（kernel 6.18.31 + `AKoo7/openwrt` realtek-elnath target）：FIT RAM boot、SPI-NAND/UBI、串口、DSA 4×LAN、HW-NAT/L3FE 双向线速、GPHY phylink 自协商、Wi-Fi 6 (RTL8852CE + RTL8192XBE)、硬件 L2 交换、从 factory 分区读 MAC。
- 7DR6430 的 5G 是 **RTL8934TR (Wi-Fi 7 4×4)**，不是已验证的 RTL8852CE；无公开驱动/固件证据，是最大单点风险。

## 128MB SPI-NAND 分区表（TP-Link 同族基准）

来自 Archer AX10/AX1500 V3（RTL9607Cv2，同为 128MB ESMT F50L1G41LB，2K 页 / 64B OOB / 128KiB 擦除块）；7DR6430 使用 DS35Q1GB-IB 同为 128MB，布局大概率一致，但**必须以 7DR6430 的 `printenv` / `mtd list` / `/proc/mtd` 复核**。

| 偏移 | 大小 | 名称 | 用途 |
|---|---|---|---|
| 0x00000000 | 1MiB | boot | BL1 + TF-A + U-Boot |
| 0x00100000 | 1MiB | env | U-Boot 环境变量 |
| 0x00200000 | 51MiB | ubi_device | 系统 A (UBI/UBIFS) |
| 0x03500000 | 51MiB | ubi_device_1 | 系统 B (UBI/UBIFS) |
| 0x06800000 | 8MiB | userconfig | 用户配置 |
| 0x07000000 | 8MiB | tp_data | `radio.bin` (5825B 射频校准)、`default-mac` (6B)、`device-id` (47B)、`pin` (9B)、`product-info` (276B) |
| 0x07800000 | 4MiB | paniclog | 崩溃日志 |
| 0x07c00000 | 4MiB | defaults | 出厂默认配置 |

## 中断号说明（重要）

GPL-GP3000 的 dtsi 中 `interrupts = <GIC_SPI 38 IRQ_TYPE_LEVEL_HIGH>` 这类尖括号内容在网页抓取时被 HTML 解析剥离，因此板级 DTS 中的 `interrupts = <0 0 4>` 是**编译占位值，不能直接用于真机**。补齐方法：

1. 在能直连 GitHub 的环境执行 `git clone https://github.com/jameywine/GPL-for-GP3000.git`；
2. 读取 `linux-5.10.x/arch/arm64/boot/dts/realtek/rtl9607F-soc_asic.dtsi` 与 `rtl9607F-soc_fpga_v8.dtsi`；
3. 把 `gic`、`per_ictl`、`ne_ictl`、`uart0/1/2`、`qspi`、`ethernet`、`wdt`、`pcie0/2`、`usb3` 等节点的 `interrupts` 逐项照抄；
4. 与 7DR6430 的 TTL bootlog 中 `OF: fdt` / `irq` 信息交叉核对。

## OpenWrt 新 target 需要移植的驱动 compatible

ElektromAn 指出的主线缺失项（来自 GPL-GP3000 的 drivers 目录，全 GPL）：
- `rtk,elnath-pinctrl`
- `cortina,ca77xx-gpio`
- `cortina,ca77xx-i2c`
- `cortina,ca-qspi`
- `cortina,venus-pcie`（ Synopsys DWC PCIe 变体，`linux-5.10.x/drivers/pci/controller/dwc`）
- `cortina,ni-interface`（含 `realtek,switchdev`、HW-NAT/L3FE）
- `cortina,serial`、`cortina,wdt`、`cortina,thermal-sensor`、`cortina,cortina-otp`
- `realtek,rtl9607f-soc-clks`、`realtek,elnath-usb2phy`、`realtek,elnath-usb3phy`、`realtek,taurus-phy`
