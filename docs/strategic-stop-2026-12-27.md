# 战略收口评估 — 2026-12-27

**结论：建议停止继续试错（战略性放弃显示问题线）。** 12-19～12-26 的本机实测 + 多轮公开检索，没有找到针对 Legion R7000 2020（82B6，Renoir + GTX 1650 10DE:1F99）在 Win7/Win8.1 的 Discrete 双屏成功且可复现的方案。不是“绝对没信息”，而是没有值得再花时间的可复现方案。

| 未解问题 | 公开检索结论 | 本机已试（均失败） |
|---|---|---|
| Win8.1 GTX 1650 Code 43 / 外接不枚举 | NVIDIA 未官方支持 Win8.1 的 1650 laptop；430.39 包不含 1F99；未找到同型成功帖 | 475.14 nvlai（Section018→019）、E-W81-OPT、原签 nvlddmkm、Canonkong 补丁等 |
| Win7 Discrete 内屏黑、外屏亮 | 无同型公开成功案例；纯 dGPU 内屏需固件 MUX/面板路径支持 | nvlai Section019；E-W7-DESK 未执行 |
| Win10 1607 GTX 1650 无物理显示 | 556.12 / 537.58 只有桌面卡孤例（GTX 970 等，且全为 Legacy/CSM）；无同型 laptop UEFI 成功 | 556.12 回移植（含 ImagePath→DriverStore）失败；537.58 未装 |
| Win7/Win8.1 AX200 蓝牙 | Intel 官方 Win7 最高 21.40.5 不含 8087:0029；无成熟第三方方案 | ibtusb + 证书链（12-24 已回退） |
| Win8.1 Vega 7 | 无 Win8.1 实机成功案例 | 未验证（Discrete 下无 iGPU） |

收口建议：
- 停止所有驱动/注册表/引导实验，保留当前可用态：Win7 能进、Win8.1 能进且 Wi-Fi 驱动正常、Win10 仍 Basic Display。
- 只在出现「同机型 82B6 / 同 10DE:1F99 / 同 OS / 同 Discrete+CSM关」的实测成功帖时再开一局，否则不再投入。
- 537.58 回退包不装：唯一未执行的 Plan B，但公开依据只有一块 GTX 970 的孤例（GitHub 2 stars），不改变“停止试错”的结论。

证据：`test-results/windows-8.1/2026-12-25.md`、`test-results/windows-7/2026-12-26.md`、`docs/02-research-tasks.md` T5。
