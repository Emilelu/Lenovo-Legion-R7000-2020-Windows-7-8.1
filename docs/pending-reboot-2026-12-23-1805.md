# 待重启实验清单（2026-12-23 18:05 快照）

**唯一目标配置：独显直连(Discrete) + CSM 关（纯 UEFI），内屏 + 外屏 都亮（三系统一致）。**

| 系统 | 已落盘改动/实验 | 重启后自动验收 |
|---|---|---|
| Win10 LTSB 2016 (VHDX, UEFI, Discrete) | 556.12 test-signed 驱动；cert 已信任；testsigning；ImagePath→DriverStore；NVCPL 解包 | C:\\NVIDIA\\verify-win10-gpu.cmd → verify-win10-gpu.txt |
| Win8.1 (G:) | 网卡/WDI+KMDF 1.31；蓝牙 WDF；NdisImPlatform Start=4；**E-W81-OPT**（删 EnableMsHybrid；nvpciflt 服务/class/桥 UpperFilters/文件） | C:\\Windows\\Temp\\verify-win81-netbt.ps1 → verify-win81.txt（含 GPU 快照 + iGPU present） |
| Win7 (H:) | 网卡 WiFi 设置 + 蓝牙 WDF/过滤；**E-W7-DESK**：H:\NVIDIA-475.14-desktop 已复制，RunOnce NVIDIA475DesktopInstall 自动装 nv_dispi 桌面节 | C:\\Windows\\Temp\\verify-win7-wifi-bt.ps1 → verify-win7.txt（含 GPU 快照） |

备注：Win8.1/Win7 网卡蓝牙验收与显卡模式无关，但本次请直接按目标配置启动（Win7 CSM 关用「UefiSeven Win7 no-CSM」菜单条）。
回滚：G-SYSTEM-backup-20261223-before-optimus.bin（E-W81-OPT 前）、J-SYSTEM-backup-20261223-before-imagepath.bin（Win10 ImagePath）、H 的 SYSTEM/SOFTWARE 已有多份备份（Reports/Backups）。
