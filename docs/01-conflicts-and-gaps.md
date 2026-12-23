# 01 — 矛盾、重复与缺口

## A. 相互矛盾（保留两说，不覆盖）

| 项目 | 来源 A | 来源 B | 当前处理 |
|---|---|---|---|
| Win8.1 AMD Vega7 驱动 | 交接文档：无驱动，Basic Display，未找到 Win8.1 Renoir 方案 | 实盘 2026-12-23：DriverStore 有 `c7372507.inf` 27.20.20911.1001（oem10），显示类 0001 绑定 AMD Radeon(TM) Graphics | 记为 **Unverified 冲突**：驱动“在盘上”≠“可用”；须实测确认显示/加速是否正常，按任务 2 验证 |
| Win8.1 NVIDIA 驱动形式 | 交接文档：仅改 `nv_dispi.inf`，nvlddmkm.sys 原版 | 实盘：`oem2.inf nvlai.inf` 30.0.14.7514 + `nvhda`；历史会话也做过 nv_dispi 改法 | 两版都曾出现；以实盘为准记录“当前是 nvlai”；nv_dispi 变体记为历史 |
| Win7 ACPI 0xA5 / 0x7B | 交接文档“仍有 0xA5 与 0x7B 两类问题需要独立解决” | 历史会话：0xA5 已用 acpi.sys 24056 解决；0x7B 已用 NVMe CDD 改 stornvme 解决，Win7 可启动 | 记为 **已解决（Confirmed by boot）**；交接文档该行按旧状态处理 |
| Win7 NVIDIA 驱动 | 交接文档：Hybrid 下双显卡正常工作，可扩展外屏（Confirmed） | 12-22 用户：“装了修改的显卡驱动 一重启就黑屏，实锤不兼容” | 不覆盖：前者为交接文档最终状态，后者是 iGPU 驱动未就位/安装方式不同阶段；以最终状态为准，但测试条件必须记录 |
| Win8.1 网卡 | 交接文档未提 | 用户 2026-12-23：“8.1 现在网卡驱动是坏的” | 新增未解决项，待采集错误码/设备状态 |

## B. 重复信息（合并去重）

- 硬件 ID 与显示路由：两份来源一致；保留在 `hardware-specifications.md` 与 `display-routing.md`。
- 0xA5/0x7B 是不同问题：两处都强调，单独成节（`acpi-compatibility.md`、`nvme-storage.md`）。
- Win8.1 475.14 测试失败结论：交接文档与历史会话一致，不再推荐 Canonkong 475.14 补丁。

## C. 缺口（未取得证据）

1. Win8.1 Code 43 的 nvlddmkm 日志、setupapi.dev.log、GPU-Z VBIOS、WDDM 初始化错误。
2. Win8.1 Vega 7 驱动是否实际工作（当前实盘有 c7372507）。
3. Win7 Discrete 内屏黑的 eDP/GOP/VBIOS 证据。
4. Win7 “两个魔改 EFI” 的来源/修改点/可复现性（当前只知道哈希和版本）。
5. 8.1 网卡驱动损坏的具体设备/错误码。
6. AX200 Wi-Fi/蓝牙在 Win7/Win8.1 的最终结果。
7. Win10 LTSB 2016 556.12 回移植在 R7000 的实测结果。
