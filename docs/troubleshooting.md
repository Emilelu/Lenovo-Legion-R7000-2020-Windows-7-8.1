# Troubleshooting

## Win7

### 0xA5 ACPI_BIOS_ERROR
→ 换 `acpi.sys` 6.1.7601.24056（Rireki patch）；备份原文件。详见 `acpi-compatibility.md`。

### 0x7B INACCESSIBLE_BOOT_DEVICE
→ 查 CDD `PCI#CC_010802` 的 Service 是否指向错误驱动（如 secnvme）；改 stornvme；确认 Start=0。详见 `nvme-storage.md`。

### Discrete 内屏黑、外屏亮
→ 未解决。见 `02-research-tasks.md` T3。先收集 nvlddmkm 日志与 Code 状态。

### 开 CSM 卡 Legion logo（历史，UefiSeven 造成）
→ 恢复 `bootmgfw.efi` 原版（UefiSeven 只用于 no-CSM）。当前 Win7 已用 I: 的两个 Win7 bootmgfw 文件。

### no-CSM 启动
→ 见 `bios-uefi-csm.md`；回退用 `.bak`。

## Win8.1

### GTX 1650 Code 43 / 外接不枚举
→ 未解决。收集日志；不要重复 Canonkong 475.14 补丁。
- `wevtutil qe System /q:"*[System[Provider[@Name='nvlddmkm']]]" /f:text /c:30`
- `wevtutil qe System /q:"*[System[Provider[@Name='Display']]]" /f:text /c:30`
- `sc query nvlddmkm`
- `reg query "HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm" /v Start`

### 网卡驱动损坏（2026-12-23 用户报告）
→ 待采集：设备管理器设备名/错误码；`netsh wlan show drivers`；System 日志。

## Win10 LTSB 2016

### 设备管理器显示正常但“显示高级设置”是基本显示适配器，无亮度/分辨率/NVIDIA 控制面板
→ 先确认显示适配器列表（NVIDIA vs Microsoft Basic vs AMD）；Win10 1607 可能缺 Renoir iGPU 驱动；NVIDIA Control Panel 是 DCH AppX（nvcplui.exe）。见 `windows-10-ltsb-2016-nvidia-55612-backport.md`。
