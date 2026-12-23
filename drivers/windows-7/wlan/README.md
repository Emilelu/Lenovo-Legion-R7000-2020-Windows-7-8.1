# Windows 7 — Intel AX200 Wi-Fi / Bluetooth

| 字段 | 内容 |
|---|---|
| 驱动名称 | Canonkong 24.20.2.1 Win7 WDI（netwtw08-5-systemroot-for-netwtw08-sys-addreg.inf → Netwtw10）+ KMDF-NDIS-WDI |
| 原始下载 | https://github.com / 无忧论坛（bbs.wuyou.net/forum.php?mod=viewthread&tid=448278）；本地：Prepared/AX200-Win7 |
| 修改者 | Canonkong；EAZY BLACK 签名 |
| 原始版本 | 24.20.2.1 |
| 修改内容 | WDI/KMDF 回移植（ndis.sys, Wdf01000.sys, WdfLdr.sys, WdiWiFi.sys 等） |
| 支持的 Windows | Windows 7 SP1 x64（非官方） |
| 支持 PCI ID | 8086:2723（AX200） |
| 安装方式 | DISM 注入 / 系统内安装 + KMDF-NDIS-WDI install.cmd |
| 签名 | 需要 testsigning（替换系统文件） |
| 需要 CSM | 不适用 |
| 真实硬件实测 | 部分：驱动初始化成功；连接失败（历史） |
| 实测结果 | WLAN 8002 / ReasonCode 163851（0x2800B）；改 WirelessMode=63、ChannelMaskBand52/52J=0xFFFFFFFF 待验证。蓝牙根因 Confirmed（12-23）：ibtusb.inf catalog 0x80096002 失败退回 bth.inf；修复已落盘（设备键 LowerFilters=ibtusb / ConfigFlags=0 / Service=BTHUSB，ibtusb.sys 放回 drivers，USERTrust/Sectigo 证书链，ControlSet002 同步），待重启验证 |
| 已知问题 | WLAN 连接失败（待验 63/全频段）；蓝牙修复待重启验证；RunOnce `verify-win7-wifi-bt.ps1` 自动验收（含 GPU 快照） |


