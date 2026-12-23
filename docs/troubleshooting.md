# Troubleshooting

## Win7

### 0xA5 ACPI_BIOS_ERROR
→ 换 `acpi.sys` 6.1.7601.24056（Rireki patch）；备份原文件。详见 `acpi-compatibility.md`。

### 0x7B INACCESSIBLE_BOOT_DEVICE
→ 查 CDD `PCI#CC_010802` 的 Service 是否指向错误驱动（如 secnvme）；改 stornvme；确认 Start=0。详见 `nvme-storage.md`。

### Discrete 内屏黑、外屏亮
→ 未解决。见 `02-research-tasks.md` T3。先收集 nvlddmkm 日志与 Code 状态。

### 开 CSM 卡 Legion logo（历史，UefiSeven 造成）
→ UefiSeven 已不在当前启动链（S:/I: 无 UefiSeven 文件/BCD 条目）。当前 Win7 CSM 关启动用 I: ESP 的魔改 `bootmgfw.efi`/`bootx64.efi`（811,520 B，11.1.7601.27515，NotSigned，归档 `boot/efi/win7-esp/`）。H: 残留 `u7gop.sys`/`u7kbd.sys` 服务（Start=0，历史遗留，ntbtlog 曾加载 19 次，待定）。

### no-CSM 启动
→ 见 `bios-uefi-csm.md`；CSM 关用 I: 的魔改 EFI（不是 UefiSeven；固件项 {3cff417e…} → I:）；回退用 `.bak`。

## Win8.1

### GTX 1650 Code 43 / 外接不枚举
→ 未解决。收集日志；不要重复 Canonkong 475.14 补丁。
- `wevtutil qe System /q:"*[System[Provider[@Name='nvlddmkm']]]" /f:text /c:30`
- `wevtutil qe System /q:"*[System[Provider[@Name='Display']]]" /f:text /c:30`
- `sc query nvlddmkm`
- `reg query "HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm" /v Start`

### 网卡驱动损坏（2026-12-23，已修复文件，待重启）
→ 根因（Confirmed）：`wdiwifi.sys` 缺失 + 旧 `ndis.sys` 无 WDI 导出 + KMDF 1.13 对 1.15 不匹配。修复：复制 `ndis.sys 10.0.9926.0`、`WdiWiFi.sys 10.0.19041.488`、KMDF 1.31 套件（Wdf01000/WdfLdr/WppRecorder/SleepStudyHelper）到 `G:\Windows\System32\drivers\`；新 ndis 缺 `NdisIMVBusDeviceUpdate` 导出 → `NdisImPlatform` Start 3→4。备份 `G:\WDI-Backup-20261223`、`G:\WDF-Backup-20261223`、`D:\Files\System\BIOS Rescue\G-SYSTEM-backup-20261223.bin`。验证：`netsh wlan show drivers`、设备管理器蓝牙名称。

### 蓝牙（Win7 / Win8.1）
→ Win8.1：`Wdf01000` Event 1 `Driver Version 1.15 > Kmdf Lib 1.13` → 换 KMDF 1.31 套件。
→ Win7：`ibtusb.inf` catalog 0x80096002 安装失败退回 bth.inf；手动设备键 `LowerFilters=ibtusb`、`Service=BTHUSB`、`ConfigFlags=0`，`ibtusb.sys` 放 `System32\drivers\`，并导入 USERTrust Root + Sectigo CA 证书链（见 windows-7-installation.md）。

## Win10 LTSB 2016

### 设备管理器显示正常但“显示高级设置”是基本显示适配器，无亮度/分辨率/NVIDIA 控制面板
→ 已排除 iGPU（`VEN_1002` 未枚举，Discrete 模式；`Control\Video` 仅 BasicDisplay，`GraphicsDrivers\Configuration` 内屏 SHP1574 挂在 1414:008D Basic Display）。`NvAPI_Initialize -6`、`Services\nvlddmkm\Enum` 缺失 → nvlddmkm 未接管。NVCPL 改用解包的 `C:\NVIDIA\ControlPanel\nvcplui.exe` 快捷方式；VHDX 无 PowerShell（powershell.exe 不存在），RunOnce 已改用 `C:\NVIDIA\verify-win10-gpu.cmd`（原 Add-AppxPackage RunOnce 已删）。
验证命令（重启后）：
- `Get-CimInstance Win32_VideoController | fl Name,DriverVersion,Status`
- `Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-PnP'} -MaxEvents 50 | ? {$_.Message -match 'nvlddmkm'}`
- `Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='nvlddmkm'} -MaxEvents 20`
- 检查 `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Enum` 是否出现、显示类键 `HardwareInformation.AdapterString` 是否变为 NVIDIA GeForce GTX 1650。
