# Lenovo Legion R7000 2020 — Windows Compatibility & Tweak Records

Lenovo Legion R7000 2020（平台 82B6，Ryzen 7 4800H + GTX 1650 Laptop）在 **Windows 7 SP1 x64、Windows 8.1 x64、Windows 10 LTSB 2016（1607）、Windows 11** 下的安装、显示路由、驱动兼容性、启动链，以及蓝牙 / AirPods 双系统与音频（Equalizer APO）实验记录。

> 状态标记（全仓库通用）：**Confirmed** = 本机真实硬件实测确认；**Probable** = 有外部证据/部分验证；**Unverified** = 只有理论推测或他人未复现的说法。不要把 Unverified 写成实测结论。
>
> 本仓库不重新分发闭源驱动二进制；只放文档、原始下载链接、SHA-256、补丁说明与安装脚本。原版文件在本地实验环境保留（例外：`boot/efi/win7-esp/` 按用户要求存档本机 Win7 ESP 的魔改启动文件与 BCD 枚举，用于复现 CSM 关启动链）。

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

**当前系统布局（2026-12-23 18:1x 更新）：**

- Disk 0 = SK Hynix HFS512GD9TNI（512 GB，GPT）：p1 ESP（S:）→ Windows 11 BCD，条目：Windows 11（C:）、Windows 10（`D:\2016ltsb.vhdx`）、Windows 8.1（G:）、`Windows 7 (CSM)`（`{8e7b69ec…}` → H:）。S: 的 `bootmgfw.efi` 为 Win11 原版 2,855,368 B。
- Disk 1 = WD Blue SN570（500 GB，GPT）：p1 E: OPENCORE、p2 F: Exchange、p3 150 GB 未知、p4 G: WIN8.1（32.5 GB）、p5 I: WIN7-EFI（262 MB）、p6 H: WIN7（26.3 GB）。
- Windows 7 走 **西数盘独立 ESP（I:）**：`I:\EFI\Microsoft\Boot\bootmgfw.efi` 与 `I:\EFI\Boot\bootx64.efi` 均为 811,520 B（字节相同，SHA-256 `f87ea036…`）的 Win7 boot manager（11.1.7601.27515，**NotSigned**，PE security dir 0），同目录有 2,855,368 B 的原版 Win11 boot manager 备份 `*.bak`。**用户确认 12-23：关 CSM 的启动就是 I: 这两个魔改 EFI，不是 UefiSeven**；文件与 I:/S: BCD 枚举已归档 `boot/efi/win7-esp/`（改点来源仍 Unverified，见 `docs/bios-uefi-csm.md`）。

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
- [docs/windows-11/bluetooth-airpods-dualboot.md](docs/windows-11/bluetooth-airpods-dualboot.md) — Windows 11 蓝牙地址（0xFC31）、AirPods 双系统、BtAudioUtil 与 Equalizer APO 共存、锁屏「断连」实为 MagicPods 自动暂停
- [docs/acpi-compatibility.md](docs/acpi-compatibility.md)
- [docs/nvme-storage.md](docs/nvme-storage.md)
- [docs/troubleshooting.md](docs/troubleshooting.md)
- [docs/test-matrix.md](docs/test-matrix.md)
- [docs/research-notes-2026-12-23.md](docs/research-notes-2026-12-23.md) — 网络检索记录
- [docs/unsolved-research-2026-12-23.md](docs/unsolved-research-2026-12-23.md) — 未解显示问题调研与方案（E-W81-OPT / MDL 先例）
- [docs/pending-reboot-2026-12-23-1805.md](docs/pending-reboot-2026-12-23-1805.md) — 待重启实验清单
- [patches/](patches/) — 可复现修改说明（NVIDIA 475.14 INF、556.12 回移植、acpi.sys）
- [docs/sources/handover-2026-12-23.md](docs/sources/handover-2026-12-23.md)
- [docs/sources/nvidia-556.12-backport-session-summary.md](docs/sources/nvidia-556.12-backport-session-summary.md)
- [drivers/](drivers/) — 按 OS / 设备的驱动索引（每条含版本、来源、修改、实测状态）
- [test-results/](test-results/) — 实测记录
- [scripts/](scripts/) — 采集硬件 ID / 驱动 / 日志的脚本；[scripts/verify-after-reboot/](scripts/verify-after-reboot/) — 三套系统重启后验收脚本（Win10 GPU / Win8.1 网卡蓝牙 / Win7 蓝牙 Wi-Fi）；[scripts/bluetooth/](scripts/bluetooth/) — 蓝牙地址 / 开机恢复 / Equalizer APO 恢复脚本与任务注册
- [docs/manual-guides/](docs/manual-guides/) — 三套系统重启验收的手动操作指引（与 `D:\` 根目录的 4 份 txt 相同）
- [docs/cleanup-2026-12-27.md](docs/cleanup-2026-12-27.md) — C:/D: 过程产物清理记录（12-27）
- [references/](references/) — 上游项目与论坛讨论
- [boot/efi/win7-esp/](boot/efi/win7-esp/) — Win7 ESP（I:）魔改 EFI 与 I:/S: BCD 枚举存档（CSM 关启动链，不是 UefiSeven）

## 一句话状态

- **Windows 7**：Vega 7 Fix4 已实测（完整硬件加速）；Hybrid 下双显卡可工作并可扩展外屏；**Discrete 下内屏黑、外屏亮**；0xA5/0x7B 已解；no-CSM 用 Win7 ESP（I:）上的魔改 bootmgfw.efi（不是 UefiSeven；归档 `boot/efi/win7-esp/`）。**2026-12-24 更正：12-23 的蓝牙 `LowerFilters=ibtusb`/证书链实验已全部回退；Wi-Fi `WirelessMode=63` + 52 频段掩码保留；H: 的 KMDF/WDI 1.31 栈是 12-22 原配（USN 证实 12-23 未动，勿换微软 1.11）；E-W7-DESK RunOnce 自动安装已撤（包在 `H:\NVIDIA-475.14-desktop`）。** **12-26 用户确认 Win7 已可进入系统。**
- **Windows 8.1**：**GTX 1650 报 Code 43 / 外接显示器不枚举**（P0 未解）；Vega 7 是否有真正可用的 Win8.1 驱动待确认（文档与实盘有矛盾）；**网卡：12-23 的 KMDF 1.31 套件已证伪（12-24 17:45 UEFI 启动 Wdf01000.sys 0xc0430007），19:54 已回滚到历史 WDI-win8 方案（Wdf01000 1.15 + WdfLdr 1.13 + WppRecorder 6.3 + ndis 10.0.9926.0 + WdiWiFi 10.0.19041.488，NdisImPlatform Start=4），待重启验证**；**E-W81-OPT 已落盘（按 Win7 Optimus 安装态补 nvpciflt 服务/桥 UpperFilters/class、删 EnableMsHybrid、InfSection→Section019）**，验收脚本已加 GPU 快照。12-25 05:55 verify：启动已恢复、Wi-Fi 设备 status=OK；**GTX 1650 仍 Code 43（E-W81-OPT 无效）、蓝牙 err=10**。
- **Windows 10 LTSB 2016**：已有 NVIDIA 556.12 回移植（1507–1709）文档与测试签名/Code 52 方案；包在 `G:\NVIDIA_556.12_Backport_Win10_1507-1709`，Code52 修复在 `G:\Code52-Fix`。实盘已装 oem40/nvlti 32.0.15.5612 + test-signed nvlddmkm + 证书 + testsigning，**NVCPL 已解包到 `C:\NVIDIA\ControlPanel`（快捷方式 `nvcplui.exe`）**；VHDX 无 PowerShell → RunOnce 改用 `cmd /c "C:\NVIDIA\verify-win10-gpu.cmd"`；`Services\nvlddmkm\ImagePath` 已改指 DriverStore 副本；公开先例（MDL：1507/1607 LTSB + 556.12 成功，需 Legacy/CSM）。13:39 启动（3085 表明签名强制已放宽）后 NvAPI 仍 -6、图形配置键仍挂在 Basic Display → **12-24 09:43 复测仍 Basic Display（未解）**。

- **Windows 11**：蓝牙地址用 Intel 0xFC31 改为 `BA:9A:2A:55:E6:7C`（非持久，开机任务 `BT-Address-Restore-AtBoot` 重发）；AirPods 双系统共用配对；BtAudioUtil 调 AAC 码率 / 切 codec 会重建 A2DP 节点，Equalizer APO 由 `EqualizerAPO-AirPods-AutoRestore` 自动重绑。详见 `docs/windows-11/bluetooth-airpods-dualboot.md`。

## 引用与规则

- 所有外部来源见 [references/upstream-projects.md](references/upstream-projects.md) 和 [references/forum-discussions.md](references/forum-discussions.md)。
- 本仓库的结论分级与证据要求见 `docs/00-knowledge-base.md` 第 0 节。
- 不要重复推荐已实测失败的方案（Canonkong 475.14 内核补丁对 GTX 1650 Mobile 无效）。
