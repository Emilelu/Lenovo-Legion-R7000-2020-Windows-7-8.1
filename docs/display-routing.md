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
