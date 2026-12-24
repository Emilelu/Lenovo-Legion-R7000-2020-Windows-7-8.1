# 待重启实验清单（2026-12-23 18:05 快照）

> **2026-12-24 20:20 更正：** Win8.1 的 KMDF 1.31 套件已回滚（见 windows-8.1-installation.md 文末）→ 现为历史 WDI-win8 方案；Win7 的蓝牙 `LowerFilters`/证书链已回退、E-W7-DESK RunOnce 已撤；Win7 WDF/WDI 1.31 原配未动，WirelessMode 63 保留。本表其余项仍待重启。

**唯一目标配置：独显直连(Discrete) + CSM 关（纯 UEFI），内屏 + 外屏 都亮（三系统一致）。**

| 系统 | 已落盘改动/实验 | 重启后自动验收 |
|---|---|---|
| Win10 LTSB 2016 (VHDX, UEFI, Discrete) | 556.12 test-signed 驱动；cert 已信任；testsigning；ImagePath→DriverStore；NVCPL 解包 | C:\NVIDIA\verify-win10-gpu.cmd → verify-win10-gpu.txt |
| Win8.1 (G:) | 网卡=历史 WDI-win8（12-24 19:54 回滚 KMDF 1.31）；NdisImPlatform Start=4；**E-W81-OPT**（删 EnableMsHybrid；nvpciflt 服务/class/桥 UpperFilters/文件）；**19:0x nvlddmkm.sys（drivers + DriverStore）换回原签 `0d26db0c…`**（原 Riolin 版备份 `G:\NVIDIA-Backup-20261223\*-nvlddmkm.sys.riolin`） | C:\Windows\Temp\verify-win81-netbt.ps1 → verify-win81.txt（含 GPU 快照 + iGPU present） |
| Win7 (H:) | Wi-Fi 设置（WirelessMode 63/52）；WDF/WDI 1.31 原配未动；12-23 蓝牙实验已回退；**E-W7-DESK** 包在 H:\NVIDIA-475.14-desktop，RunOnce 已撤 | C:\Windows\Temp\verify-win7-wifi-bt.ps1 → verify-win7.txt（含 GPU 快照） |

备注：Win8.1/Win7 网卡蓝牙验收与显卡模式无关，但本次请直接按目标配置启动（Win7 CSM 关 = Win7 ESP I: 上的魔改 bootmgfw.efi，固件启动项 {3cff417e…}；不是 UefiSeven）。
回滚：G-SYSTEM-backup-20261223-before-optimus.bin（E-W81-OPT 前）、J-SYSTEM-backup-20261223-before-imagepath.bin（Win10 ImagePath）、H 的 SYSTEM/SOFTWARE 已有多份备份（Reports/Backups）。


## 本地备份/回滚点（D:\Files\System\BIOS Rescue，2026-12-23 18:3x 核对）

| 文件 | 大小 | SHA-256 前 32 位 | 时间 | 用途 |
|---|---|---|---|---|
| G-SYSTEM-backup-20261223.bin | 10,747,904 B | 6e5fff06a8b1b1617a8ff546193d92a7 | 15:36 | G: 禁用 NdisImPlatform 前 SYSTEM |
| H-SYSTEM-backup-before-btfix.bin | 14,155,776 B | 10431d36714800063696b3a652656990 | 15:38 | H: 蓝牙修复前 SYSTEM |
| J-SYSTEM-backup-20261223-before-imagepath.bin | 11,010,048 B | 97ef333c8fc227af69c31ee1d3999038 | 13:46 | Win10 ImagePath→DriverStore 前 SYSTEM |
| G-SYSTEM-backup-20261223-before-optimus.bin | 10,747,904 B | ee2b1d2ea175c45f70cbf9efdc794ec3 | 17:42 | G: E-W81-OPT 前 SYSTEM |

- G:\WDI-Backup-20261223\：ndis.sys、Wdf01000.sys；G:\WDF-Backup-20261223\：Wdf01000.sys、WdfLdr.sys、WppRecorder.sys。
- G:\NVIDIA-Backup-20261223\：drivers-nvlddmkm.sys.riolin、driverstore-nvlddmkm.sys.riolin（均 37,172,648 B / `b4fa31c2…`，CN=Riolin Limited 重签版；19:0x 换回原签前备份）。
- 430.39 官方 Win7/8.1 包：Downloads\Drivers\430.39-desktop-win8-win7-64bit-international-whql.exe = 517,156,320 B，SHA-256 fe2d6c797657c4fe9a4000d4807f4be0ab2bc3f70114de7d6a99618efc093281（与 notebook 同名包字节相同；INF 不含 1F99）。

- Win10 Plan B：`537.58-desktop-win10-win11-64bit-international-dch-whql.exe`（Downloads\Drivers，675,738,080 B / `d6345abe…dcb93`）已完整解包到 `Downloads\Prepared\NVIDIA-537.58-DCH-full`；1F99.3A43 只在 `nvltig.inf` 的 `...17098` 节（Section317），1607 的 `...14393` 节不含 → 暂未安装（详见 patches/windows-10/nvidia-537.58-dch-plan-b.md）。

- Win10 Plan B 预备：lightdev0 补丁 zip 缺 nvltig.inf；已同配方自打 `Downloads\Prepared\NVIDIA-537.58-DCH-1607-1F99-patch\Display.Driver\nvltig.inf`（8,725,023 B / `d2dd7b9a…`）备用（未安装）。

- Win10 回退包已就位：VHDX `C:\NVIDIA\537.58-1607\`（完整解包 + 自打 nvltig.inf `d2dd7b9a…` + nvltig.inf.orig + README；1,415 文件 / 2.72 GB）；若 556.12 重启仍失败，直接在 Win10 运行 `C:\NVIDIA\537.58-1607\setup.exe`。

注：VHDX mtime 19:34 是本次挂载写入（放入 537.58 回退包）所致，**不再是重启指示**；判断是否重启改看 VHDX 内 `J:\Users\Administrator\verify-win10-gpu.txt` 是否存在或用户告知。
