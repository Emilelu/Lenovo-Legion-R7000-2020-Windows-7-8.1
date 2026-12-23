# Windows 8.1 — Intel AX200 Wi-Fi / Bluetooth

| 字段 | 内容 |
|---|---|
| 驱动名称 | Intel Wi-Fi 22.150.0.3（netwtw08.inf）+ Win8.1 WDI 回移植；Intel BT 22.120.0.3（ibtusb.inf） |
| 原始下载 | 本地 Win81-Drivers/02-AX200-WiFi-BT-WDI；Wuyou 帖 |
| 修改者 | Canon-控（WDI 回移植）/ 本项目 |
| 原始版本 | 22.150.0.3 / 22.120.0.3 |
| 修改内容 | Win8.1 WDI 3 个 sys 替换 + wdiwifi-service.reg；ibtusb.inf 加 PID_0029 |
| 支持的 Windows | Windows 8.1 x64（非官方） |
| 支持 PCI ID | 8086:2723；USB 8087:0029 |
| 安装方式 | DISM / 系统内 |
| 签名 | testsigning |
| 需要 CSM | 不适用 |
| 真实硬件实测 | 历史：曾工作（1.2Gbps 截图）；用户 2026-12-23 报告现在 8.1 网卡驱动坏了 |
| 实测结果 | 根因 Confirmed（12-23）：`wdiwifi.sys` 缺失 + 旧 ndis 无 WDI 导出 + KMDF 1.13/1.15 不匹配；修复文件已落盘（ndis 10.0.9926.0、WdiWiFi 10.0.19041.488、KMDF 1.31 套件；NdisImPlatform Start=4），待重启验证 |
| 已知问题 | 见 docs/windows-8.1-installation.md；RunOnce `verify-win81-netbt.ps1` 自动验收（含 GPU 快照 + iGPU present） |


