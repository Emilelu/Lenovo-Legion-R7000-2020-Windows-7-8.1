# Win8.1 NVIDIA 475.14 nv_dispi — 加入 10DE:1F99 / SUBSYS 3A4317AA

原版：NVIDIA 475.14 desktop 包，`Display.Driver/nv_dispi.inf`。该 INF 原本没有 1F99。
修改：在 `[NVIDIA_Devices.NTamd64.6.3]`、`.6.2`、`.6.1` 各加一行，指向 Section186（桌面 GTX 1650 1F0A 使用的节）：

```
%NVIDIA_DEV.1F99.3A43.17AA% = Section186, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA
```

`[Strings]` 加 `NVIDIA_DEV.1F99.3A43.17AA = "NVIDIA GeForce GTX 1650"`。

- 状态：**未解决**（Win8.1 仍 Code 43 / 外接不枚举；INF 匹配≠驱动工作）。
- 当前实盘（2026-12-23）G: 的 NVIDIA 包是 nvlai.inf 30.0.14.7514（oem2），不是 nv_dispi；两者都曾在历史中出现。
- 不要重复 Canonkong 475.14 内核补丁（已证实无效）。
- **12-23 新线索（E-W81-OPT）**：G: 实装用 nvlai（`NTamd64.6.3`→Section018 MSHybrid，EnableMsHybrid=1、无 nvpciflt），而 Win7 的 `NTamd64.6.1`→Section019（Optimus：NVSupportOptimus=1、NVBusUpperFilter=nvpciflt、带 nvpciflt.sys、无 EnableMsHybrid）。已按 Win7 的 Optimus 安装态给 G: 补 nvpciflt 服务/桥 UpperFilters/class、删 EnableMsHybrid、InfSection→Section019（备份 `G-SYSTEM-backup-20261223-before-optimus.bin`），待重启验证。
- **驱动文件核对**：G: `nvlddmkm.sys` = 37,172,648 B / sha256 `b4fa31c2…` / UnknownError / CN=Riolin Limited —— 与 nvlai 原包（37,177,912 B / `0d26db0c…` Valid）及 dartraiden 包（37,177,760 B / `520de39b…` / CN=Atheros）都不同，来源 Unverified；**19:0x 已换回原签 `0d26db0c…`（37,177,912 B Valid NVIDIA，备份 `G:\NVIDIA-Backup-20261223\*-nvlddmkm.sys.riolin`）；Riolin 版与原版 PE 逐节 0 差异（仅重签）**。`nvpciflt.sys` = 42,536 B / `76f8a08d…` Valid NVIDIA。
