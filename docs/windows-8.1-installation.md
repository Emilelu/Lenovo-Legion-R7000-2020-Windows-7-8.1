# Windows 8.1 x64 安装/驱动状态

## 当前（2026-12-23 实盘）

- G:（32.5 GB NTFS，6.3.9600.22221）。海力士 ESP BCD 条目 `{4f59989f...}`，testsigning Yes。
- DriverStore（DISM）：
  - oem2 `nvlai.inf` 30.0.14.7514（NVIDIA GeForce GTX 1650）
  - oem3 `nvhda.inf` 1.3.38.60
  - oem10 `c7372507.inf` 27.20.20911.1001（AMD Radeon Graphics）
  - oem4 `netwtw08.inf` 22.150.0.3（Intel AX200 Wi-Fi）
  - oem5 `ibtusb.inf` 22.120.0.3（Intel Bluetooth）
- 显示类键：0000 = oem2 NVIDIA；0001 = oem10 AMD。

> 注：交接文档记载“无 AMD 驱动 / NVIDIA 只改 nv_dispi.inf”。实盘与文档冲突，见 `01-conflicts-and-gaps.md`。用户 2026-12-23 报告：**8.1 现在网卡驱动是坏的**（具体未查）。

## 已知实测结果（交接文档）

| BIOS 模式 | CSM | 内屏 | HDMI/DP | GTX1650 状态 |
|---|---|---|---|---|
| Hybrid | 未明确 | 正常 | 均无法检测外屏 | 设备管理器显示正常 |
| Discrete | 开 | 黑屏 | 外屏可进入桌面 | **Code 43** |
| Discrete | 关 | 黑屏 | 黑屏 | 未确认 |

- 单显示器；Win+P 无投影选项；检测无反应。
- PhysX 拓扑：内屏挂在 Microsoft Basic Display Adapter 下，GTX1650 没有显示器连接（与 Hybrid 路由相符）。

## 已试无效（不要重复）

- 仅改 NVIDIA 475.14 `nv_dispi.inf` 加硬件 ID → 不能解决 Code 43 / 外屏不枚举。
- Canonkong 修改版 475.14 内核补丁（nvlddmkm_475.14）→ 仍然 Code 43。
- Win8.1 Hybrid 下只靠当前 NVIDIA 驱动 → HDMI/DP 不枚举。

## 待办

- 取 nvlddmkm / Display / Kernel-PnP / setupapi.dev.log 证据。
- 核实 AMD c7372507 在 Win8.1 的实际状态（是否工作）。
- 查“网卡驱动是坏的”。

## 网卡问题诊断（2026-12-23 实盘，只读）

- 设备：`PCI\VEN_8086&DEV_2723&SUBSYS_00848086&REV_1A` → Driver `{4d36e972...}\0003`，Service=`Netwtw10`，ConfigFlags=0。
- DriverStore 有 `netwtw08.inf_amd64_4499326083c6013b`（含 Netwtw08/Netwtw10.sys），`G:\Windows\System32\drivers\Netwtw10.sys` 存在（4,946,512 B）。
- 但 **`G:\Windows\System32\drivers\wdiwifi.sys` 不存在**，而 `wdiwifi` 服务存在（ImagePath `system32\DRIVERS\wdiwifi.sys`, Start=3）→ 这是 8.1 Wi-Fi 坏掉的直接嫌疑：Win8.1 的 WDI 回移植文件（WdiWiFi.sys/ndis.sys/Wdf01000.sys）未安装或丢失。
- 对照源：`Win81-Drivers\02-AX200-WiFi-BT-WDI\WDI-win8\{ndis.sys, Wdf01000.sys, WdiWiFi.sys, wdiwifi-service.reg}`。
- 修复方向：把三个 sys 复制到 `G:\Windows\System32\drivers\`，导入 wdiwifi-service.reg，重启；测试 `netsh wlan show drivers`。


### 已执行修复（2026-12-23 14:0x）

- 已备份原文件到 `G:\WDI-Backup-20261223\{ndis.sys,Wdf01000.sys}`。
- 已把 `WDI-win8\{ndis.sys(1128000 B, 9cd2be47…), Wdf01000.sys(886552 B, 2e9e9ed1…), WdiWiFi.sys(955968 B, 5c6b9c18…)}` 复制到 `G:\Windows\System32\drivers\`（SYSTEM 权限 takeown/icacls）。
- 验证：`wdiwifi` 服务 Start=3、ImagePath `system32\DRIVERS\wdiwifi.sys`，`Parameters\ForceLogsInMiniDump=1`。
- 需要重启 Win8.1 验证 `netsh wlan show drivers` 和网络是否恢复。

## 2026-12-23 15:xx 追加修复（已落盘，待重启验证）

### NdisImPlatform 与全量闭包扫描（Confirmed）

- 新 `ndis.sys` 10.0.9926.0 不再导出 `NdisIMVBusDeviceUpdate`，而 `NdisImPlatform.sys`（NIC teaming/LBFO 服务，按需启动）导入它 → 若不处理，该驱动会在需要时加载失败。
- `G:\Windows\System32\drivers` 312 个驱动全量扫描：除系统基线的 ordinal 导入（acpi.sys/condrv.sys/msgpioclx.sys/msgpiowin32.sys 的 NTOSKRNL ord1-3）外，只有 `NdisImPlatform.sys` 有真实缺失。
- 修复：`G:\Windows\System32\config\SYSTEM` 的 `ControlSet001\Services\NdisImPlatform` `Start` 3 → 4（禁用；`ControlSet002` 无此服务）。备份：`D:\Files\System\BIOS Rescue\G-SYSTEM-backup-20261223.bin`。
- `G:\Windows\System32\DriverStore\FileRepository` 468 个 `.sys` 对新 NDIS/WDF 的导入闭包扫描：0 处缺失（Confirmed）。
- 对 `wdiwifi` / `Netwtw10` / `ibtusb` 的依赖（WDFLDR、WPPRECORDER、NDIS、NETIO、CNG `SystemPrng`、SLEEPSTUDYHELPER）逐一验证可解析（Confirmed）。

### KMDF 1.31 套件（替换原 1.13）

- `Wdf01000.sys` 830,024（1.31.19041.1151）、`WdfLdr.sys` 61,512（1.31.19041.1151）、`WppRecorder.sys` 46,152（10.0.19041.1）、`SleepStudyHelper.sys` 40,520（10.0.19041.1），均落盘 `G:\Windows\System32\drivers\`。
- 备份：`G:\WDF-Backup-20261223\`（旧 Wdf01000 1.13 / WdfLdr）。

### 重启后自动验收（2026-12-23 16:4x）

- 已把 `scripts/verify-after-reboot/verify-win81-netbt.ps1` 复制到 `G:\Windows\Temp\`。
- 已在 G: `SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce` 写入 `VerifyNetBT` = `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Windows\Temp\verify-win81-netbt.ps1"` → 登录后自动生成 `C:\Users\Administrator\verify-win81.txt`。

### 16:4x 导入闭包复核（Confirmed）

- `ndis.sys` 10.0.9926.0（307 ntoskrnl / 2 HAL / 14 NETIO / 1 WPPRECORDER）→ OK
- `wdiwifi.sys`（43 ntoskrnl / 7 WPPRECORDER / 43 NDIS / 4 NETIO / 1 CNG / 4 WDFLDR）→ OK
- `Wdf01000.sys`（217 ntoskrnl / 2 WDFLDR / 12 SLEEPSTUDYHELPER）、`WdfLdr.sys`（38）、`WppRecorder.sys`（36）、`SleepStudyHelper.sys`（19 ntoskrnl / 4 WPPRECORDER）→ OK
- `Netwtw10.sys`（98 ntoskrnl / 49 NDIS / 2 HAL / 5 WDFLDR）→ OK
- `ibtusb.sys`（DriverStore `ibtusb.inf_amd64_fc0c1fba981b4e19`，44 ntoskrnl / 6 WPPRECORDER / 4 WDFLDR）→ OK

### 验收前置（BIOS）

- Win8.1 的 GTX 1650 Code 43 仍未解决（T1/P0）。`Discrete + CSM 关` 进 8.1 必黑屏；验收网卡/蓝牙请用此前实测可进桌面的组合：Hybrid（内屏正常），或 Discrete + CSM 开（外屏亮）。网卡/蓝牙验证与显卡模式无关。

### 2026-12-23 17:0x — Code 43 证据补充（只读检查）

- G: 最近一次启动 12-22 18:25（Hybrid：`1002:1636` 与 `10DE:1F99` 两个 PCI 设备都在）：System 里 nvlddmkm 只有 3 条安装记录（17:11 SCM 7045 / UserPnp 20003，18:20 UserPnp 20003），**无 Kernel-PnP 219 加载失败**；setupapi 最近的 problem 是 Netwtw10 `0x27` 与 ibtusb `0x25`（不是 GPU）→ Hybrid 下 nvlddmkm 能加载，与“设备管理器显示正常”一致。
- Kernel-PnP Configuration 里 10DE 只有 10FA 音频的 400/410，没有 GPU 的 411；Enum 设备键当前无 `Problem` 值（Hybrid 正常态）。
- 结论：Code 43 只在 Discrete（GPU 接管内屏）时出现，当前 G: 日志未保留 411/ProblemStatus → 需在 `Discrete + CSM 开` + 外接屏进系统后重采（T1 步骤）。
