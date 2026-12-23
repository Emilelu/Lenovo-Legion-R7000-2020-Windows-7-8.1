# 显示路由（已确认）

| BIOS 显卡模式 | 笔记本内屏 | HDMI | USB-C DP |
|---|---|---|---|
| Hybrid（混合） | AMD Vega 7 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |
| Discrete（独显直连） | NVIDIA GTX 1650 | NVIDIA GTX 1650 | NVIDIA GTX 1650 |

推论：

- Hybrid 模式下内屏与外接显示器由不同 GPU 负责。
- Hybrid 下 Vega 7 驱动缺失不能解释 HDMI / DP 不枚举。
- Discrete 下内屏也需要 GTX 1650 正常驱动和初始化。
- HDMI / USB-C DP 都走 GTX 1650，不应归因于 Vega 7。
- 不能用 Hybrid 下内屏正常推断 GTX 1650 的 eDP 输出正常。

当前观测（2026-12-23，交接文档）：
- Win7 Hybrid：内屏正常 + 外屏可扩展。
- Win7 Discrete：内屏黑 + 外屏可亮。
- Win8.1 Discrete + CSM 开：外屏可进桌面、内屏黑、GTX 1650 Code 43。
- Win8.1 Hybrid：内屏正常、外接不枚举、设备管理器“正常”。
- Win10 LTSB 2016（用户 2026-12-23 最新反馈）：设备管理器显示正常，但显示高级设置仍为“基本显示适配器”，无法调亮度/分辨率，无 NVIDIA 控制面板。→ 见 `docs/windows-10-ltsb-2016-nvidia-55612-backport.md` 的“当前观测”。


## 2026-12-23 18:4x 更新（目标配置与傍晚实验）

- **用户目标（18:02）**：三套系统都要在 **Discrete（独显直连）+ CSM 关（纯 UEFI）** 下内屏 + 外屏都亮；Hybrid + CSM 开 只是旧临时态；D:\ 四份指引的 BIOS 前置已按此改写（Win7 CSM 关 = I: 魔改 EFI，非 UefiSeven）。
- **Win8.1**：E-W81-OPT 已落盘 —— 475.14 nvlai 的 `NTamd64.6.3` 走 Section018（MSHybrid：`EnableMsHybrid=1`、无 nvpciflt），Win7 的 `6.1` 走 Section019（Optimus：`NVSupportOptimus=1`、`NVBusUpperFilter=nvpciflt`、带 nvpciflt.sys、无 EnableMsHybrid）；已按 Win7 安装态给 G: 补 `nvpciflt` 服务/桥 UpperFilters/class、删 EnableMsHybrid、InfSection→Section019。备份 `G-SYSTEM-backup-20261223-before-optimus.bin`，待重启验证。
- **Win7**：E-W7-DESK 已备好（dartraiden 475.14 nv_dispi 桌面节，1F99.3A43→Section186；`H:\NVIDIA-475.14-desktop` + RunOnce `NVIDIA475DesktopInstall`），待重启验证 Discrete 内屏。
- **Win10 LTSB 2016**：VHDX 为 UEFI + Discrete（无 iGPU 枚举）；556.12 仍未接管（Basic Display / NvAPI -6 / 无 PnP 219）；`Services\nvlddmkm\ImagePath` 已改指 DriverStore 副本；无 PowerShell → RunOnce 改 `verify-win10-gpu.cmd`。公开先例（MDL）在 1507/1607 LTSB 用 556.12 成功且只用 Legacy/CSM。
- 完整待重启清单见 `docs/pending-reboot-2026-12-23-1805.md`。
