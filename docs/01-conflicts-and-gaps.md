# 01 — 矛盾、重复与缺口

## A. 相互矛盾（保留两说，不覆盖）

| 项目 | 来源 A | 来源 B | 当前处理 |
|---|---|---|---|
| Win8.1 AMD Vega7 驱动 | 交接文档：无驱动，Basic Display，未找到 Win8.1 Renoir 方案 | 实盘 2026-12-23：DriverStore 有 `c7372507.inf` 27.20.20911.1001（oem10），显示类 0001 绑定 AMD Radeon(TM) Graphics | 记为 **Unverified 冲突**：驱动“在盘上”≠“可用”；须实测确认显示/加速是否正常，按任务 2 验证 |
| Win8.1 NVIDIA 驱动形式 | 交接文档 / 实盘文档曾写：仅改 `nv_dispi.inf`，nvlddmkm.sys 原版 | 实盘（12-23 18:3x）：`oem2.inf nvlai.inf` 30.0.14.7514 + `nvhda`；**G: `nvlddmkm.sys` 37,172,648 B / SHA-256 `b4fa31c2…` / UnknownError / CN=Riolin Limited（与 nvlai 原包 37,177,912 B / `0d26db0c…` Valid 和 dartraiden 37,177,760 B / `520de39b…` 都不同）** | 两版都曾出现；以实盘为准记录“当前是 nvlai + Riolin 重签 nvlddmkm”；nv_dispi 变体记为历史；G: 驱动来源记为 Unverified；**19:0x 已把 G: nvlddmkm.sys（drivers + DriverStore）换回原签 `0d26db0c…`（37,177,912 B Valid NVIDIA），备份 `G:\NVIDIA-Backup-20261223\{drivers,driverstore}-nvlddmkm.sys.riolin`；Riolin 版与原版 32 个 PE 节逐字节相同（仅重签）** |
| Win7「12-23 KMDF-NDIS-WDI 是破坏源」 | 用户 12-24 怀疑 12-23 往 H: 塞 KMDF 套件 | USN journal：H: 的 Wdf01000/WdfLdr/WppRecorder/SleepStudyHelper/WdiWiFi/ndis 最后写入 12-22 10:48–10:49，12-23 无 WDF/WDI/NDIS/Netwtw 写入；ntbtlog 12-22 16:58 已加载 | 已澄清：H: 的 KMDF/WDI 1.31 栈是 12-22 Win7 Wi-Fi 原配，未动；12-23 只回退蓝牙、保留 Wi-Fi 注册表 |
| Win7 ACPI 0xA5 / 0x7B | 交接文档“仍有 0xA5 与 0x7B 两类问题需要独立解决” | 历史会话：0xA5 已用 acpi.sys 24056 解决；0x7B 已用 NVMe CDD 改 stornvme 解决，Win7 可启动 | 记为 **已解决（Confirmed by boot）**；交接文档该行按旧状态处理 |
| Win7 NVIDIA 驱动 | 交接文档：Hybrid 下双显卡正常工作，可扩展外屏（Confirmed） | 12-22 用户：“装了修改的显卡驱动 一重启就黑屏，实锤不兼容” | 不覆盖：前者为交接文档最终状态，后者是 iGPU 驱动未就位/安装方式不同阶段；以最终状态为准，但测试条件必须记录 |
| Win8.1 网卡 | 交接文档未提 | 用户 2026-12-23：“8.1 现在网卡驱动是坏的”；实盘定位（Confirmed）：`wdiwifi.sys` 缺失 + 旧 ndis 无 WDI 导出 + KMDF 1.13/1.15 不匹配（setupapi：Netwtw10 0xC000026C/0x27、ibtusb 0x25） | **12-24 已更正**：12-23 15:32 的 KMDF 1.31 套件有害（12-24 17:45 启动 0xc0430007 @ Wdf01000.sys）→ 19:54 回滚到历史 WDI-win8 方案（Wdf01000 1.15.10240.19624 / WdfLdr 1.13 / WppRecorder 6.3 / ndis 10.0.9926.0 / WdiWiFi 10.0.19041.488；删 SleepStudyHelper；NdisImPlatform Start=4；归档 G:\KMDF-1.31-Henan-Backup-20261224\） |

## B. 重复信息（合并去重）

- 硬件 ID 与显示路由：两份来源一致；保留在 `hardware-specifications.md` 与 `display-routing.md`。
- 0xA5/0x7B 是不同问题：两处都强调，单独成节（`acpi-compatibility.md`、`nvme-storage.md`）。
- Win8.1 475.14 测试失败结论：交接文档与历史会话一致，不再推荐 Canonkong 475.14 补丁。

## C. 缺口（未取得证据）

1. Win8.1 Code 43 的 nvlddmkm 日志、setupapi.dev.log、GPU-Z VBIOS、WDDM 初始化错误。
2. Win8.1 Vega 7 驱动是否实际工作（当前实盘有 c7372507）。
3. Win7 Discrete 内屏黑的 eDP/GOP/VBIOS 证据。
4. Win7 “两个魔改 EFI”（I:，811,520 B，11.1.7601.27515，NotSigned）的来源/修改点/可复现性（已归档 `boot/efi/win7-esp/`；不是 UefiSeven；反汇编待做）。
5. ~~8.1 网卡驱动损坏的具体设备/错误码~~ → 已定位 Confirmed：`wdiwifi.sys` 缺失 + 旧 `ndis.sys` 无 WDI 导出 + KMDF 1.13/1.15 不匹配（setupapi：Netwtw10 0xC000026C/0x27、ibtusb 0x25）；**12-24 更正**：12-23 KMDF 1.31 已回滚，历史 WDI-win8 方案落盘待重启。

6. AX200 Wi-Fi/蓝牙在 Win7/Win8.1 的最终结果。
7. Win10 LTSB 2016 556.12 回移植在 R7000 的实测结果。
8. E-W81-OPT / E-W7-DESK / Win10 ImagePath→DriverStore 的重启验证结果。
9. Win7 H: 残留 u7gop.sys/u7kbd.sys（Start=0）与历史 ntbtlog 加载记录是否影响 Discrete 内屏。
10. Win8.1 G: 原 nvlddmkm.sys 为 CN=Riolin Limited 重签（37,172,648 B / b4fa31c2…）；19:0x 已换回 NVIDIA 原签 0d26db0c…（备份 `G:\NVIDIA-Backup-20261223\*-nvlddmkm.sys.riolin`），PE 逐节 0 差异（仅重签）→ 来源待查（疑第三方 475.14 重打包安装器）；待重启验证 Code 43。
