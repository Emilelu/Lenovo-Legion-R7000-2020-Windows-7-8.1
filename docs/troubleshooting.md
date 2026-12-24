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

### 网卡驱动：12-24 已回滚 12-23 的 KMDF 1.31（2026-12-24）

→ **Confirmed**：12-24 17:45 UEFI Windows Boot Manager 在 `\Windows\system32\drivers\Wdf01000.sys` 报 `0xc0430007`（STATUS_SECUREBOOT_FILE_REPLACED，手机照片）。12-23 15:32 的 KMDF 1.31.19041.1151 套件（Henan 签，UnknownError）不能用于 Win8.1。

→ 19:54 已回滚到历史 WDI-win8 方案（Reports 12/13/22）：`Wdf01000.sys` 1.15.10240.19624（886,552 / 2e9e9ed1…，Valid Microsoft）、`WdfLdr.sys` 1.13.9600.16384（60,224 / 6493f0c8…）、`WppRecorder.sys` 6.3.9600.16384（23,392 / 3390dd32…），删 `SleepStudyHelper.sys`；保留 ndis 10.0.9926.0 / WdiWiFi 10.0.19041.488 / Netwtw10 22.150.0.3，NdisImPlatform Start=4。旧 1.31 四件在 `G:\KMDF-1.31-Henan-Backup-20261224\`。

### 蓝牙（Win7 / Win8.1）

→ Win8.1：不要再用 KMDF 1.31 套件（已证伪）；Wdf01000 1.15 已恢复，ibtusb 待验。

→ Win7：12-23 的 ibtusb / LowerFilters / USERTrust-Sectigo 证书链是盲试，已 12-24 20:1x 全部回退。无公开成熟方案（Intel 官方 Win7 最高 21.40.5 不含 8087:0029）→ 停止，设备保持通用 BTHUSB。

## Win10 LTSB 2016

### 设备管理器显示正常但“显示高级设置”是基本显示适配器，无亮度/分辨率/NVIDIA 控制面板
→ 已排除 iGPU（`VEN_1002` 未枚举，Discrete 模式；`Control\Video` 仅 BasicDisplay，`GraphicsDrivers\Configuration` 内屏 SHP1574 挂在 1414:008D Basic Display）。`NvAPI_Initialize -6`、`Services\nvlddmkm\Enum` 缺失 → nvlddmkm 未接管。NVCPL 改用解包的 `C:\NVIDIA\ControlPanel\nvcplui.exe` 快捷方式；VHDX 无 PowerShell（powershell.exe 不存在），RunOnce 已改用 `C:\NVIDIA\verify-win10-gpu.cmd`（原 Add-AppxPackage RunOnce 已删）。
验证命令（重启后）：
- `Get-CimInstance Win32_VideoController | fl Name,DriverVersion,Status`
- `Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-PnP'} -MaxEvents 50 | ? {$_.Message -match 'nvlddmkm'}`
- `Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='nvlddmkm'} -MaxEvents 20`
- 检查 `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Enum` 是否出现、显示类键 `HardwareInformation.AdapterString` 是否变为 NVIDIA GeForce GTX 1650。
