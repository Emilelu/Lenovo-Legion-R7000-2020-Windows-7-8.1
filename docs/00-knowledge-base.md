# 00 — 整合知识库（2026-12-23）

本文件整合三个来源：
1. 用户提供的项目交接文档 `r7000 2020 win7+8.1文档.md`（2026-12-23，GB18030 原文）。
2. 历史会话记录（2026-12-19 ~ 2026-12-23，本仓库所在项目）。
3. 2026-12-23 13:54 对当前磁盘/注册表/DriverStore 的实盘只读检查。

原文与原文摘录保留在 `docs/sources/`，**不以整合为由覆盖任何已有结论**；冲突记录在 `docs/01-conflicts-and-gaps.md`。

## 0. 证据等级

- **Confirmed**：本机真实硬件实测（用户确认或可复核的日志/注册表证据）。
- **Probable**：有可追溯的外部证据或部分验证，但未在 R7000 上完成。
- **Unverified**：只有理论推测、单条论坛说法或未复现的实验。

## 1. 硬件平台与 ID（Confirmed）

| 设备 | 硬件 ID / 信息 |
|---|---|
| 机型 | Lenovo Legion R7000 2020（82B6），BIOS EUCN41WW |
| CPU | AMD Ryzen 7 4800H |
| iGPU | AMD Radeon Vega 7 (Renoir) — `PCI\VEN_1002&DEV_1636&SUBSYS_3A3F17AA&REV_C6` |
| dGPU | NVIDIA GeForce GTX 1650 Laptop (TU117M) — `PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA&REV_A1` |
| 无线 | Intel Wi-Fi 6 AX200 — `PCI\VEN_8086&DEV_2723&SUBSYS_00848086&REV_1A` |
| 蓝牙 | `USB\VID_8087&PID_0029` |
| 声卡 | Realtek ALC257 — `HDAUDIO\FUNC_01&VEN_10EC&DEV_0257&SUBSYS_17AA387D&REV_1000` |
| NVIDIA HDMI Audio | `PCI\VEN_10DE&DEV_10FA&SUBSYS_10FA10DE&REV_A1` |
| AMD HDA Controller | `PCI\VEN_1022&DEV_15E3&SUBSYS_381B17AA&REV_00` |
| AMD USB xHCI | `PCI\VEN_1022&DEV_1639&SUBSYS_381617AA&REV_00` |
| 内屏 | LQ156T1JW05 |
| 存储 | SK Hynix HFS512GD9TNI-L2A0B（512GB）、WD Blue SN570 500GB（NVMe，`VEN_15B7&DEV_501A`） |

## 2. 显示路由（Confirmed — 不得重新询问）

| BIOS 显卡模式 | 内屏 | HDMI | USB-C DP |
|---|---|---|---|
| Hybrid（混合） | AMD Vega 7 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |
| Discrete（独显直连） | NVIDIA GTX 1650 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |

推论（已写入交接文档）：Hybrid 下外接显示问题不能归因于 Vega 7；Discrete 下内屏也需要 GTX 1650 正常工作；不能用 Hybrid 下内屏正常推断 Discrete 内屏 eDP 正常。

## 3. 启动与固件（当前实盘状态，2026-12-23）

- BIOS：EUCN41WW，Hybrid/Discrete 模式，CSM 开关。
- **Disk0 SK Hynix ESP（S:）**：Windows 11 的 BCD，条目：Windows 11（C:）、Windows 8.1（G:）、Windows 10（`D:\2016ltsb.vhdx`）；`bootmgfw.efi` 为 2,855,368 B 原版（SHA-256 d8ee3eb9…）。
- **Disk1 WD SN570 独立 ESP（I:，262MB）**：Windows 7 专用。`I:\EFI\Microsoft\Boot\bootmgfw.efi` 与 `I:\EFI\Boot\bootx64.efi` 为 811,520 B，版本 11.1.7601.27515（Win7 boot manager）；同名 `.bak` 为 2,855,368 B 的 Win11 boot manager。用户报告：**替换这两个文件后，关闭 CSM 仍能启动 Win7**。来源/修改内容未确认 → Unverified。
- 历史会话中尝试过 UefiSeven-Next / UltraWinEFI / Quibble / CSM 相关 shim；结论是：UefiSeven-Next 作为 bootmgfw 时 CSM 开会卡 Legion logo，仅适合 no-CSM；后来恢复原版 bootmgfw。该记录作为背景，当前 Win7 的 no-CSM 启动由上述两个 Win7 bootmgfw 文件负责。

## 4. 各 OS 驱动状态

### 4.1 Windows 7 SP1 x64（H:，6.1.7601 系）

**已确认成功**
- **AMD Vega 7**：`AMD Radeon-iCafe 21.11.1-Win7-64Bit-APU-Fix4`（1002:1636）已安装并实测完整硬件加速。当前 DriverStore：`c7372507.inf` 27.20.20911.1001（oem17）+ amdfendr。
- **NVIDIA GTX 1650**：已安装 475.14（nvlai.inf，30.0.14.7514，oem31；nvhda oem32）。交接文档确认：Hybrid 下 AMD + NVIDIA 双显卡可工作，内屏正常，外接可扩展；关闭 CSM 后 Hybrid 仍正常扩展；**Discrete 下内屏黑、外屏可亮**。
- 历史记录：在 iGPU 驱动未就位的早期，装 NVIDIA 475.14 后重启黑屏；在注入 iGPU Fix4 后（Hybrid）装 NVIDIA 可工作。该差异说明测试条件重要（见冲突清单）。
- **ACPI 0xA5**：历史会话通过 Rireki/Win7_ACPI_Patch 的修改版 `acpi.sys`（6.1.7601.24056，331,840 B）解决；当前 H: 的 acpi.sys 即该版本。
- **0x7B**：历史会话定位为 NVMe 驱动/CDD 配置（曾指向 Samsung secnvme，后改 stornvme 等）；后续 Win7 可正常启动，属已解决（细节见 `docs/nvme-storage.md`）。

**未解决**
- **Discrete 内屏黑**（外屏正常）— 见研究任务 3。
- no-CSM 的“两个魔改 EFI”来源/可复现性未确认。

**外设（历史会话，未定案）**
- AX200 Wi-Fi：Canonkong 24.20.2.1（Netwtw10）+ KMDF-NDIS-WDI 已注入；WLAN 日志 11000→11010→11001→8002，ReasonCode 163851（0x2800B，The specific network is not available）。后改 WirelessMode 63、ChannelMaskBand52 0xFFFFFFFF（待测）。
- 蓝牙：曾注入 Intel BT 22.120.0.3（ibtusb.inf，oem28，USB\VID_8087&PID_0029）；原 BTHUSB Event 17 failed。结果未确认。

### 4.2 Windows 8.1 x64（G:，6.3.9600.22221）

**交接文档记录（2026-12-23）**
- AMD Vega 7：无驱动，Microsoft Basic Display Adapter，内屏正常；未找到用户实测确认的 Win8.1 Renoir 1002:1636 方案。注意 Fix4 是 Win7 方案，不要直接认定 Win8.1 可用；Canonkong B25 不是 Renoir。
- NVIDIA：使用 475.14 包，仅改 `nv_dispi.inf` 添加 GTX 1650 Mobile 硬件 ID；30.0.14.7514；nvlddmkm.sys 原版未替换。属于社区 INF 强配，不是官方支持。
- 测试矩阵：
  - Hybrid：内屏正常，HDMI/DP 均无法检测外屏，设备管理器正常（GTX 1650 无显示器连接，PhysX 拓扑仅内屏挂 Basic Display）。
  - Discrete + CSM 开：外屏能进完整 Windows 桌面，内屏黑，GTX 1650 报 **Code 43**，只有 1 个显示器，Win+P 无选项。
  - Discrete + CSM 关：内外屏均黑（未确认）。
- 已试无效：仅改 475.14 INF、Canonkong 修改版 475.14 内核补丁（仍 Code 43）。不要重复推荐。
- 未获取诊断：nvlddmkm 事件日志、Display/Kernel-PnP 错误、setupapi.dev.log、GPU-Z VBIOS、驱动初始化失败原因。

**实盘检查（2026-12-23 13:54，DISM + 注册表）**
- DriverStore 有：`nvlai.inf` 30.0.14.7514（oem2，NVIDIA）、`nvhda.inf` 1.3.38.60（oem3）、`c7372507.inf` 27.20.20911.1001（oem10，AMD）、`netwtw08.inf` 22.150.0.3（oem4）、`ibtusb.inf` 22.120.0.3（oem5）等。
- 显示类键：`{4d36e968...}\0000` = oem2.inf / NVIDIA GeForce GTX 1650 / 30.0.14.7514；`\0001` = oem10.inf / AMD Radeon(TM) Graphics / 27.20.20911.1001。
- **与交接文档冲突**：文档说 Win8.1 无 AMD 驱动 / NVIDIA 仅改 nv_dispi.inf；实盘是 c7372507 与 nvlai 都在。处理见 `01-conflicts-and-gaps.md`。
- **用户最新报告（2026-12-23）**：8.1 现在网卡驱动是坏的。
  - 实盘诊断（12-23）：设备 Service=`Netwtw10`、Netwtw10.sys 存在；但 **`G:\Windows\System32\drivers\wdiwifi.sys` 缺失**（服务 wdiwifi 存在）→ 很可能是 WDI 回移植文件没装/丢失。详见 `windows-8.1-installation.md`。

### 4.3 Windows 10 LTSB 2016（1607，`D:\2016ltsb.vhdx`）

- BCD 条目：`{a8668c6a-fdf3-11f1-8253-002b672c3503}`，device/osdevice `vhd=[D:]\2016ltsb.vhdx`，testsigning Yes。
- NVIDIA 556.12 回移植（Guru3D 帖，dabvblov_153）：目标 1507–1709，GTX 900–RTX 40；包含 54 个 INF 修改、3 处 nvlddmkm.sys 字节补丁、测试签名 + Code 52 修复。完整摘要见 `docs/windows-10-ltsb-2016-nvidia-55612-backport.md` 与 `docs/sources/nvidia-556.12-backport-session-summary.md`。
- 在 R7000 上 **Unverified**。
- **用户最新观测（2026-12-23）**：Win10 设备管理器显示正常，但“显示高级设置”仍显示 **基本显示适配器**，不能调亮度/分辨率，**没有 NVIDIA 控制面板** → 该回移植尚未真正接管显示（见 `windows-10-ltsb-2016-nvidia-55612-backport.md`）。

## 5. 关键历史实验记录（摘要）

| 日期 | 实验 | 结果 |
|---|---|---|
| 12-19 | Win7 VHD：Vega7 Fix4 注入 | 成功（完整加速，Confirmed） |
| 12-19 | Win8.1 VHDX：iGPU Fix4 注入 | 装上后桌面短暂出现随后黑（当时状态） |
| 12-21 | Win7 0xA5 → acpi.sys 24056 | 通过 ACPI；进入下一关 0x7B |
| 12-21 | Win7 0x7B → CDD 改 stornvme | 后续可启动 |
| 12-22 | Win7 清 NVIDIA 残留 → iGPU Fix4 注入 → UefiSeven-Next | UefiSeven 在 CSM 开会卡 logo；CSM 关可用（仅 u7gop 帧缓冲） |
| 12-22 | 8.1 用 dartraiden 475.14 + 改 nv_dispi | 之后用户删除 8.1 VHDX，结果未完成 |
| 12-23 | 用户重装 8.1 到 G:、Win10 到 VHDX、Win7 独立 ESP 魔改 EFI | 当前布局（见上） |

## 6. 当前未解决问题（按优先级）

1. Win8.1 GTX 1650 Code 43 / 外接显示器不枚举（P0）。
2. Win8.1 Vega 7 是否有真可用驱动（文档与实盘矛盾，P1）。
3. Win7 Discrete 内屏黑（P1）。
4. Win7 no-CSM 魔改 EFI 来源与可复现性（P2）。
5. Win8.1 网卡驱动损坏（用户 12-23 报告，P1/P2）。
6. Win10 LTSB 2016 556.12 回移植在 R7000 上的验证（P1 新增线）。
