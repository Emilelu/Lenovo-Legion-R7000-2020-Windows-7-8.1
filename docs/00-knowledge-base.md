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
- **Disk1 WD SN570 独立 ESP（I:，262MB）**：Windows 7 专用。`I:\EFI\Microsoft\Boot\bootmgfw.efi` 与 `I:\EFI\Boot\bootx64.efi` 为 811,520 B（字节相同，SHA-256 `f87ea036…`），版本 11.1.7601.27515（win7sp1_ldr_escrow.241212-0631，Microsoft Boot Manager，**NotSigned**，PE security dir 0）；同名 `.bak` 为 2,855,368 B 的 Win11 boot manager（Valid）。**用户确认（12-23 18:1x）：Win7 关 CSM 的启动就是 I: 这两个魔改 EFI，不是 UefiSeven。** 已归档 `boot/efi/win7-esp/`。来源/改点未确认 → Unverified。
- 历史会话中尝试过 UefiSeven-Next / UltraWinEFI / Quibble / CSM 相关 shim；UefiSeven-Next 作为 bootmgfw 时 CSM 开会卡 Legion logo，后来回滚。**现状（18:1x 实盘）：S:/I: 无 UefiSeven 文件或 BCD 条目，UefiSeven 不在当前启动链；当前 Win7 的 no-CSM 启动由上述 I: 两个 Win7 bootmgfw 负责（用户确认）**。仅 H: 残留 `u7gop.sys`/`u7kbd.sys`（11,704 / 12,216 B，Valid）与 Start=0 服务（历史遗留；ntbtlog 里 u7gop 曾加载 19 次；是否影响 Discrete 内屏待验）。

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
- no-CSM 的“两个魔改 EFI”（I:，811,520 B / 11.1.7601.27515 / NotSigned）来源与改点未确认（已归档 `boot/efi/win7-esp/`）。

**外设（2026-12-24 20:1x 更正）**
- AX200 Wi-Fi（可用原配）：Canonkong 24.20.2.1（Netwtw10）+ KMDF-NDIS-WDI，是 12-22 10:48 已落盘的原始工作栈（USN 12-23 无 WDF/WDI 写入 → 12-23 没动它）；保留 `WirelessMode=63`、`ChannelMaskBand52/52J=0xFFFFFFFF`（ControlSet001+002）。WLAN 旧症 8002 / ReasonCode 163851（0x2800B）；待按目标配置重启复验。
- 蓝牙（未解决，停止盲试）：Intel BT 22.120.0.3（ibtusb.inf，oem28）12-22 catalog 0x80096002 失败退回 bth.inf；12-23 的 `LowerFilters=ibtusb`/证书链/驱动副本 **已于 12-24 20:1x 全部回退**。公开无 8087:0029 的 Win7 成熟方案（Intel 官方 Win7 最高 21.40.5 不含该 ID）→ 不再改。设备保持通用 BTHUSB。

### 4.2 Windows 8.1 x64（G:，6.3.9600.22221）

**交接文档记录（2026-12-23）**
- AMD Vega 7：无驱动，Microsoft Basic Display Adapter，内屏正常；未找到用户实测确认的 Win8.1 Renoir 1002:1636 方案。注意 Fix4 是 Win7 方案，不要直接认定 Win8.1 可用；Canonkong B25 不是 Renoir。
- NVIDIA：交接文档写的是 475.14 包仅改 `nv_dispi.inf`、nvlddmkm.sys 原版；**实盘（12-23 18:3x）G: 当前是 nvlai.inf（oem2）+ nvlddmkm.sys 37,172,648 B / SHA-256 `b4fa31c2…` / UnknownError / 签名者 CN=Riolin Limited（非 NVIDIA 原签，也非 nvlai 原包 37,177,912 B / `0d26db0c…` Valid，也非 dartraiden 37,177,760 B / `520de39b…`）→ 来源 Unverified）；**19:0x 已换回原签 `0d26db0c…`（37,177,912 B，Valid NVIDIA，drivers + DriverStore；备份 `G:\NVIDIA-Backup-20261223\*-nvlddmkm.sys.riolin`），PE 逐节对比 Riolin 版与原版 0 差异（仅重签，无代码补丁）**；nvpciflt.sys 42,536 B / `76f8a08d…` Valid。属于社区 INF 强配，不是官方支持。
- 测试矩阵：
  - Hybrid：内屏正常，HDMI/DP 均无法检测外屏，设备管理器正常（GTX 1650 无显示器连接，PhysX 拓扑仅内屏挂 Basic Display）。
  - Discrete + CSM 开：外屏能进完整 Windows 桌面，内屏黑，GTX 1650 报 **Code 43**，只有 1 个显示器，Win+P 无选项。
  - Discrete + CSM 关：内外屏均黑（未确认）。
- 已试无效：仅改 475.14 INF、Canonkong 修改版 475.14 内核补丁（仍 Code 43）。不要重复推荐。
- 未获取诊断（Discrete 下 Code 43 现场）：nvlddmkm/Display/Kernel-PnP 失败日志、GPU-Z VBIOS；Hybrid 最近启动无 Kernel-PnP 219、无 Problem，setupapi 的 problem 仅 Netwtw10 0x27 / ibtusb 0x25。（12-23 18:3x 发现 G: nvlddmkm.sys 为 Riolin 重签版 37,172,648 B / `b4fa31c2…`；19:0x 已换回原签 `0d26db0c…` 并备份；Riolin 版与原版 PE 逐节 0 差异，仅重签。）

**实盘检查（2026-12-23 13:54，DISM + 注册表）**
- DriverStore 有：`nvlai.inf` 30.0.14.7514（oem2，NVIDIA）、`nvhda.inf` 1.3.38.60（oem3）、`c7372507.inf` 27.20.20911.1001（oem10，AMD）、`netwtw08.inf` 22.150.0.3（oem4）、`ibtusb.inf` 22.120.0.3（oem5）等。
- 显示类键：`{4d36e968...}\0000` = oem2.inf / NVIDIA GeForce GTX 1650 / 30.0.14.7514；`\0001` = oem10.inf / AMD Radeon(TM) Graphics / 27.20.20911.1001。
- **与交接文档冲突**：文档说 Win8.1 无 AMD 驱动 / NVIDIA 仅改 nv_dispi.inf；实盘是 c7372507 与 nvlai 都在。处理见 `01-conflicts-and-gaps.md`。
- **用户报告（2026-12-23）**：8.1 现在网卡驱动是坏的。
  - 12-24 更正（Confirmed）：12-23 15:32 的 KMDF 1.31 套件导致 12-24 17:45 UEFI 启动报 `\Windows\system32\drivers\Wdf01000.sys` 0xc0430007（STATUS_SECUREBOOT_FILE_REPLACED，手机照片）；12-24 19:54 已回滚到历史 WDI-win8 方案：Wdf01000 1.15.10240.19624 (886,552 / 2e9e9ed1…)、WdfLdr 1.13.9600.16384 (60,224 / 6493f0c8…)、WppRecorder 6.3.9600.16384 (23,392 / 3390dd32…)，删 SleepStudyHelper；保留 ndis 10.0.9926.0 / WdiWiFi 10.0.19041.488 / Netwtw10 22.150.0.3 / NdisImPlatform Start=4。归档 `G:\KMDF-1.31-Henan-Backup-20261224\`。待重启验证。详见 `windows-8.1-installation.md`。

### 4.3 Windows 10 LTSB 2016（1607，`D:\2016ltsb.vhdx`）

- BCD 条目：`{a8668c6a-fdf3-11f1-8253-002b672c3503}`，device/osdevice `vhd=[D:]\2016ltsb.vhdx`，testsigning Yes。
- NVIDIA 556.12 回移植（Guru3D 帖，dabvblov_153）：目标 1507–1709，GTX 900–RTX 40；包含 54 个 INF 修改、3 处 nvlddmkm.sys 字节补丁、测试签名 + Code 52 修复。完整摘要见 `docs/windows-10-ltsb-2016-nvidia-55612-backport.md` 与 `docs/sources/nvidia-556.12-backport-session-summary.md`。
- 在 R7000 上 **Unverified**。
- **用户观测（2026-12-23 下午）**：Win10 设备管理器显示正常，但“显示高级设置”仍显示 **基本显示适配器**，不能调亮度/分辨率，**没有 NVIDIA 控制面板** → 该回移植尚未真正接管显示（见 `windows-10-ltsb-2016-nvidia-55612-backport.md`）。
- 12-23 傍晚核对（Confirmed）：13:39 启动有 CodeIntegrity 3085（签名强制已放宽），无 3004/3033/219；`Control\Video` 仅 BasicDisplay、`GraphicsDrivers\Configuration` 内屏挂 1414:008D Basic Display、`NvProfileUpdaterPlugin` 每分钟 `NvAPI_Initialize -6` → nvlddmkm 未完成显示初始化。`D:\2016ltsb.vhdx` 内**无 powershell.exe** → RunOnce 已改 `cmd /c "C:\NVIDIA\verify-win10-gpu.cmd"`；`Services\nvlddmkm\ImagePath` 已改指 DriverStore 副本 `nvlti.inf_amd64_f19e518817d43ac1\nvlddmkm.sys`；导入闭包对 1607 ntoskrnl 10.0.14393.2273/HAL 0 缺失（不导入 dxgkrnl.sys）。MDL 先例：556.12 在 1507/1607 LTSB 成功（Legacy/CSM）；Plan B 537.58 DCH 仅改 INF（lightdev0）。备份 `J-SYSTEM-backup-20261223-before-imagepath.bin`。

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
| 12-23 晚 | 8.1 E-W81-OPT / Win7 E-W7-DESK / Win10 ImagePath→DriverStore + cmd 验收 | 已落盘，待重启验证 |

### 2026-12-23 傍晚增量（全部已落盘、待重启验证）

- **目标配置（用户 18:02 明确）**：三套系统都要在 **独显直连 Discrete + CSM 关（纯 UEFI）** 下内屏 + 外屏都亮；Hybrid + CSM 开只是旧临时态。
- **Win8.1 E-W81-OPT**：475.14 nvlai INF 给 8.1 用 `Section018`（MSHybrid：`NvSupportMSHybrid=1`、`EnableMsHybrid=1`、无 nvpciflt），给 Win7 用 `Section019`（Optimus：`NVSupportOptimus=1`、`NVBusUpperFilter=nvpciflt`、带 nvpciflt.sys、无 EnableMsHybrid）。已按 Win7 的 Optimus 安装态改 G:：删 class0000 `EnableMsHybrid`、`InfSection→Section019`、建 `Services\nvpciflt`(Start0) + `Class\{4532C9EB...}` + 桥 1022:1633 `UpperFilters=nvpciflt`、复制 `nvpciflt.sys`（42,536 B，sha256 76f8a08d…）；备份 `D:\Files\System\BIOS Rescue\G-SYSTEM-backup-20261223-before-optimus.bin`。
- **Win8.1 验收脚本**：`verify-win81-netbt.ps1` 增加 GPU 快照（Win32_VideoController / class0000 InfSection+EnableMsHybrid / nvpciflt 服务 / 桥 UpperFilters / 屏幕数 / `iGPU VEN_1002:1636 present`）。
- **Win7 E-W7-DESK**：把 dartraiden 475.14 `nv_dispi` 桌面节（inf 加 1F99.3A43→Section186 四行）复制到 `H:\NVIDIA-475.14-desktop`（1.53 GB），H: SOFTWARE RunOnce 加 `NVIDIA475DesktopInstall = H:\NVIDIA-475.14-desktop\setup.exe -s -clean -noreboot`。假设：Discrete 无 iGPU 时 Optimus 节不去点内屏，桌面节也许能把 dGPU 当普通桌面卡点内屏。验收脚本 `verify-win7-wifi-bt.ps1` 增加 GPU/mode 快照。
- **Win10 LTSB 2016**：556.12 的 `Services\nvlddmkm\ImagePath` 已改指 DriverStore 副本 `\SystemRoot\System32\DriverStore\FileRepository\nvlti.inf_amd64_f19e518817d43ac1\nvlddmkm.sys`（同哈希 d96802d7…）；备份 `D:\Files\System\BIOS Rescue\J-SYSTEM-backup-20261223-before-imagepath.bin`。该 VHDX 没有 powershell.exe → RunOnce 改为 `cmd /c "C:\NVIDIA\verify-win10-gpu.cmd"`（删除依赖 PS 的 InstallNVCPL）。公开先例：MDL LTSB 2016 page 72，davevid468 / James Bond 007 在 1507/1607 LTSB 用 556.12 实现物理显示输出 + 硬件加速，且“只用 Legacy/CSM，不用 UEFI”；canonkong 537.58 mod / lightdev0 的 537.58 DCH 仅改 INF 作 Plan B。
- **430.39 核对**：官方 Win7/8.1 包（desktop 与 notebook 同名文件 SHA-256 完全相同）的 `nvlai.inf`/`nv_dispi.inf` **不含 1F99、无 1650 字样**，只有桌面 1F82 → 不能直接当方案。
- **Win10 Plan B 537.58 DCH**：官方包已下载并解包（`Downloads\Prepared\NVIDIA-537.58-DCH-full`，675,738,080 B / `d6345abe…`）；其 `nvltig.inf` 分 `...14393` / `...17098` 两节，**1F99.3A43 只在 `...17098` 节（Section317，NvSupportMSHybrid=1）** → 1607 不能直接匹配，需改节或加行（未安装，Unverified；见 `patches/windows-10/nvidia-537.58-dch-plan-b.md`）。**19:3x**：lightdev0 的 Release zip（1,694,016 B / `3e94ee47…`）只含 46 个 Display INF + nvhda.inf，**缺 nvltig.inf（及另 7 个）→ 不能直接用于本机**；其补丁配方 = `17098→14393` 2 处 + 清空 AddSoftware。已按同配方自打 `Downloads\Prepared\NVIDIA-537.58-DCH-1607-1F99-patch\Display.Driver\nvltig.inf`（8,725,023 B / `d2dd7b9a…`，1F99.3A43 落入 14393 节，未安装）。**19:3x 导入闭包**：537.58 `nvlddmkm.sys` 导入 HAL.dll 4 / ntoskrnl.exe 315 / NETIO.SYS 4 / ksecdd.sys 1，对 1607 导出（ntoskrnl 2,738 / HAL 90 / NETIO 504 / ksecdd 104）**0 缺失**，不导入 dxgkrnl。**19:4x**：537.58 回退包已放进 VHDX `C:\NVIDIA\537.58-1607`（完整解包 1,415 文件 / 2.72 GB，`nvltig.inf` 已换自打版 `d2dd7b9a…`，原版留 `nvltig.inf.orig`；未安装）。
- **Win7 EFI**：I: 的魔改 bootmgfw/bootx64（811,520 B）已归档 `boot/efi/win7-esp/`（含 I:/S: BCD 枚举）；H: `Windows\Boot\EFI\bootmgfw.efi` 是另一版（745,392 B，6.1.7600.16385，Valid）；S: BCD 有 `Windows 7 (CSM)` 条目 `{8e7b69ec…}`。H: 仍残留 u7gop/u7kbd（Start=0）。

## 6. 当前未解决问题（按优先级）

1. Win8.1 GTX 1650 Code 43 / 外接显示器不枚举（P0）→ E-W81-OPT 已落盘待重启验证。
2. Win8.1 Vega 7 是否有真可用驱动（文档与实盘矛盾，P1）。
3. Win7 Discrete 内屏黑（P1）→ E-W7-DESK 已备好待重启验证。
4. Win7 no-CSM 魔改 EFI 来源与可复现性（P2）→ 已归档 `boot/efi/win7-esp/`；非 UefiSeven；反汇编待做。
5. Win8.1 网卡驱动损坏（用户 12-23 报告，P1/P2）→ 12-23 KMDF 1.31 错误已回滚；历史 WDI-win8 方案已落盘（Wdf01000 1.15/WdfLdr 1.13/WppRecorder 6.3/ndis 10.0.9926.0/wdiwifi），待重启验证。
6. Win10 LTSB 2016 556.12 回移植在 R7000 上的验证（P1 新增线）→ ImagePath→DriverStore + cmd 验收已落盘待重启。
7. Win7 Wi-Fi（原配 KMDF/WDI 1.31 栈 + WirelessMode 63/52 频段）待重启验证；蓝牙盲试已回退，无公开成熟方案，停止。
8. Win10 无 PowerShell（已改 cmd 验收）；MDL 先例用 Legacy/CSM → UEFI vs CSM 变量待评估（Plan B 537.58 DCH 仅改 INF）。

### 2026-12-24 更正（最新）

- Win8.1：12-23 的 KMDF 1.31 套件已证伪并回滚到历史 WDI-win8（Wdf01000 1.15 / WdfLdr 1.13 / WppRecorder 6.3 / ndis 10.0.9926.0 / WdiWiFi 10.0.19041.488）。
- Win7：12-23 蓝牙实验已回退，Wi-Fi 原配 WDF/WDI 1.31 栈未动；WirelessMode 63/52 保留。
- 详见 `windows-8.1-installation.md` / `windows-7-installation.md` 文末与 `test-results/*/2026-12-24.md`。

### 2026-12-27 收口评估（最新）

- 12-25 05:55 `verify-win81.txt`：Win8.1 回滚后能进桌面，Wi-Fi 设备 status=OK（wdiwifi/Netwtw10 Running、7010 成功）；GTX 1650 仍 Code 43（E-W81-OPT 无效）、蓝牙 err=10。
- 12-26：用户确认 Win7 能进系统；其余问题依旧。
- 公开无同型可复现方案 → 建议战略性放弃，不再盲试。见 `docs/strategic-stop-2026-12-27.md`。
