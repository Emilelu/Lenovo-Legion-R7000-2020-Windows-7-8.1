# Lenovo Legion R7000 2020 — Windows 7 / 8.1 / 10 LTSB 2016 Compatibility Database

Lenovo Legion R7000 2020（平台 82B6，Ryzen 7 4800H + GTX 1650 Laptop）在 **Windows 7 SP1 x64、Windows 8.1 x64、Windows 10 LTSB 2016（1607）** 下的安装、显示路由、驱动兼容性、启动链和实验记录。

> 状态标记（全仓库通用）：**Confirmed** = 本机真实硬件实测确认；**Probable** = 有外部证据/部分验证；**Unverified** = 只有理论推测或他人未复现的说法。不要把 Unverified 写成实测结论。
>
> 本仓库不重新分发闭源驱动二进制。只放文档、原始下载链接、SHA-256、补丁说明与安装脚本。原版文件在本地实验环境保留。

## 当前平台快照（2026-12-23）

| 项目 | 值 |
|---|---|
| 机型 / 平台 | Lenovo Legion R7000 2020 / 82B6 |
| BIOS | EUCN41WW（有 Hybrid / Discrete 显卡模式与 CSM 开关） |
| CPU | AMD Ryzen 7 4800H |
| iGPU | AMD Radeon Vega 7 (Renoir), `PCI\VEN_1002&DEV_1636&SUBSYS_3A3F17AA&REV_C6` |
| dGPU | NVIDIA GeForce GTX 1650 Laptop (TU117M), `PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA&REV_A1` |
| 无线 | Intel Wi-Fi 6 AX200, `PCI\VEN_8086&DEV_2723&SUBSYS_00848086&REV_1A` |
| 蓝牙 | `USB\VID_8087&PID_0029` |
| 声卡 | Realtek ALC257, `HDAUDIO\FUNC_01&VEN_10EC&DEV_0257&SUBSYS_17AA387D&REV_1000` |
| 内屏 | LQ156T1JW05 |

**显示路由（已确认，不要重复询问）：**

| BIOS 显卡模式 | 内屏 | HDMI | USB-C DP |
|---|---|---|---|
| Hybrid（混合） | AMD Vega 7 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |
| Discrete（独显直连） | NVIDIA GTX 1650 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |

**当前系统布局（2026-12-23 13:54 实盘检查）：**

- Disk 0 = SK Hynix HFS512GD9TNI（512 GB，GPT）：p1 ESP（S:）→ Windows 11 BCD，条目：Windows 11（C:）、Windows 8.1（G:）、Windows 10（`D:\2016ltsb.vhdx`）。S: 的 `bootmgfw.efi` 为 Win11 原版 2,855,368 B。
- Disk 1 = WD Blue SN570（500 GB，GPT）：p1 E: OPENCORE、p2 F: Exchange、p3 150 GB 未知、p4 G: WIN8.1（32.5 GB）、p5 I: WIN7-EFI（262 MB）、p6 H: WIN7（26.3 GB）。
- Windows 7 走 **西数盘独立 ESP（I:）**：`I:\EFI\Microsoft\Boot\bootmgfw.efi` 与 `I:\EFI\Boot\bootx64.efi` 均为 811,520 B 的 Win7 boot manager（11.1.7601.27515），同目录有 2,855,368 B 的原版 Win11 boot manager 备份 `*.bak`。用户报告：替换这两个文件后 **关 CSM 也能启动 Win7**（魔改来源待确认，见 `docs/bios-uefi-csm.md`）。

## 目录

- [docs/00-knowledge-base.md](docs/00-knowledge-base.md) — **整合知识库**（交接文档 + 历史会话 + 实盘核对）
- [docs/01-conflicts-and-gaps.md](docs/01-conflicts-and-gaps.md) — 矛盾、重复、缺口清单
- [docs/02-research-tasks.md](docs/02-research-tasks.md) — 最有价值的五项研究任务 + 分步实验计划
- [docs/hardware-specifications.md](docs/hardware-specifications.md)
- [docs/display-routing.md](docs/display-routing.md)
- [docs/bios-uefi-csm.md](docs/bios-uefi-csm.md)
- [docs/windows-7-installation.md](docs/windows-7-installation.md)
- [docs/windows-8.1-installation.md](docs/windows-8.1-installation.md)
- [docs/windows-10-ltsb-2016-nvidia-55612-backport.md](docs/windows-10-ltsb-2016-nvidia-55612-backport.md)
- [docs/acpi-compatibility.md](docs/acpi-compatibility.md)
- [docs/nvme-storage.md](docs/nvme-storage.md)
- [docs/troubleshooting.md](docs/troubleshooting.md)
- [docs/test-matrix.md](docs/test-matrix.md)
- [docs/research-notes-2026-12-23.md](docs/research-notes-2026-12-23.md) — 网络检索记录
- [patches/](patches/) — 可复现修改说明（NVIDIA 475.14 INF、556.12 回移植、acpi.sys）
- [docs/sources/handover-2026-12-23.md](docs/sources/handover-2026-12-23.md)
- [docs/sources/nvidia-556.12-backport-session-summary.md](docs/sources/nvidia-556.12-backport-session-summary.md)
- [drivers/](drivers/) — 按 OS / 设备的驱动索引（每条含版本、来源、修改、实测状态）
- [test-results/](test-results/) — 实测记录
- [scripts/](scripts/) — 采集硬件 ID / 驱动 / 日志的脚本；[scripts/verify-after-reboot/](scripts/verify-after-reboot/) — 三套系统重启后验收脚本（Win10 GPU / Win8.1 网卡蓝牙 / Win7 蓝牙 Wi-Fi）
- [docs/manual-guides/](docs/manual-guides/) — 三套系统重启验收的手动操作指引（与 `D:\` 根目录的 4 份 txt 相同）
- [references/](references/) — 上游项目与论坛讨论

## 一句话状态

- **Windows 7**：Vega 7 Fix4 已实测（完整硬件加速）；Hybrid 下双显卡可工作并可扩展外屏；**Discrete 下内屏黑、外屏亮**；0xA5/0x7B 已解；no-CSM 依赖用户替换的魔改 EFI。**2026-12-23 追加修复（待重启验证）：Wi-Fi 63/全频段双 ControlSet；蓝牙改 `LowerFilters=ibtusb` + 补 USERTrust/Sectigo 证书链 + `ibtusb.sys` 放回 drivers**。
- **Windows 8.1**：**GTX 1650 报 Code 43 / 外接显示器不枚举**（P0 未解）；Vega 7 是否有真正可用的 Win8.1 驱动待确认（文档与实盘有矛盾）；**网卡/蓝牙已修复文件（wdiwifi.sys 补回 + KMDF 1.31 整套 + 新 ndis 缺导出 → 禁用 NdisImPlatform），待重启验证**。
- **Windows 10 LTSB 2016**：已有 NVIDIA 556.12 回移植（1507–1709）文档与测试签名/Code 52 方案；包在 `G:\NVIDIA_556.12_Backport_Win10_1507-1709`，Code52 修复在 `G:\Code52-Fix`。实盘已装 oem40/nvlti 32.0.15.5612 + test-signed nvlddmkm + 证书 + testsigning，**NVCPL 已解包到 `C:\NVIDIA\ControlPanel` 并加 RunOnce 安装 AppX**；但 13:39 启动（3085 表明签名强制已放宽）后 NvAPI 仍 -6、图形配置键仍挂在 Basic Display → **重启后采集 nvlddmkm 状态**。

## 引用与规则

- 所有外部来源见 [references/upstream-projects.md](references/upstream-projects.md) 和 [references/forum-discussions.md](references/forum-discussions.md)。
- 本仓库的结论分级与证据要求见 `docs/00-knowledge-base.md` 第 0 节。
- 不要重复推荐已实测失败的方案（Canonkong 475.14 内核补丁对 GTX 1650 Mobile 无效）。
