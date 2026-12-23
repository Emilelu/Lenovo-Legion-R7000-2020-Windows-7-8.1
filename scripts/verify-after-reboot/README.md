# 重启后验收脚本（verify-after-reboot）

三份脚本分别在对应系统里以**管理员** PowerShell 运行，输出写到 `%USERPROFILE%\verify-*.txt`，把结果贴回来即可。

| 系统 | 脚本 | 看什么 |
|---|---|---|
| Windows 10 LTSB 2016 | `verify-win10-gpu.ps1` | `Win32_VideoController` 是否是 NVIDIA、显示类键 `AdapterString`、`Services\nvlddmkm\Enum` 是否出现、`Control\Video` 服务、`GraphicsDrivers\Configuration` 是否 10DE、Kernel-PnP/CodeIntegrity 事件、NvProfileUpdater 日志里 NvAPI_Initialize 结果、NVCPL |
| Windows 8.1 x64 | `verify-win81-netbt.ps1` | `netsh wlan show drivers`、Netwtw10/ibtusb 设备与签名驱动、wdiwifi/Wdf 服务与驱动文件版本、Wdf01000/Kernel-PnP 事件；**GPU 快照（E-W81-OPT）：Win32_VideoController / class0000 InfSection+EnableMsHybrid / nvpciflt 服务 / 桥 UpperFilters / 屏幕数 / `iGPU VEN_1002:1636 present`** |
| Windows 7 SP1 x64 | `verify-win7-wifi-bt.ps1` | 蓝牙设备名与错误码、`LowerFilters`、ibtusb 服务、`netsh wlan show drivers`、5GHz 参数、事件；**GPU/模式快照：Win32_VideoController / iGPU present / display class InfSection / nvlddmkm+nvpciflt+amdkmdag 服务 / 屏幕数** |

运行示例：

```
powershell -ExecutionPolicy Bypass -File .\verify-win10-gpu.ps1
```

## 注意：Win10 1607 的 VHDX 里没有 PowerShell

- 该 VHDX 的 `powershell.exe` 不存在 → 用 `verify-win10-gpu.cmd`（纯 cmd：wmic/reg/wevtutil/bcdedit），输出同样写到 `%USERPROFILE%\verify-win10-gpu.txt`。
- 运行：`C:\NVIDIA\verify-win10-gpu.cmd`（RunOnce `NVIDIAVerify` 已指向它）。
- Win8.1 / Win7 有 PowerShell（4.0 / 2.0），沿用各自的 `.ps1`。
