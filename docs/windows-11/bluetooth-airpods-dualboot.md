# Windows 11：蓝牙地址、AirPods 双系统共用与 Equalizer APO

> 适用：Lenovo Legion R7000 2020（82B6）/ Intel AX200 蓝牙（`USB\VID_8087&PID_0029`）/ Windows 11（26100）。
> 状态标记沿用仓库约定：**Confirmed** = 本机实测；**Probable** = 部分证据；**Unverified** = 未复现或推测。
> 脚本：见 [scripts/bluetooth/](../../scripts/bluetooth/)。

## 0. 目标与结论

AirPods 的经典蓝牙配对按「主机蓝牙地址 + link key」绑定。Windows 与 macOS 双系统要让同一副 AirPods 直接连接，Windows 侧需要让蓝牙控制器对外呈现与 macOS 相同的地址。

本机做法：用 Intel 私有 HCI 命令 `0xFC31` 把 Windows 蓝牙地址从 `B8:9A:2A:55:E6:7C` 改为 `BA:9A:2A:55:E6:7C`（首字节置 locally-administered 位），并在每次开机后自动重发。

**Confirmed：**

- 地址可改；`BluetoothGetRadioInfo` 与 `Get-NetAdapter` 都能读到新地址。
- 地址不持久：重启或蓝牙断电后回到 `B8:...`，必须开机重发。
- 改地址会使这台电脑上所有已配对设备失效，需要重新配对（这是设备端按旧主机地址存 link key 导致的，不是 Windows bug）。

## 1. 下发 0xFC31

脚本：`change-bt-address-0xfc31.ps1`。

```powershell
# 只看当前地址与计划目标（dry run）
powershell -File .\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C
# 真正下发
powershell -File .\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C -Apply
```

实现：`IOCTL_BTH_HCI_VENDOR_COMMAND (0x00410050)` + `BTH_VENDOR_SPECIFIC_COMMAND`，`ManufacturerId=0x0002`（Intel）、`OpCode=0xFC31`、6 字节地址倒序。

**Confirmed：** 下发后 `BluetoothGetRadioInfo` 仍可能读到旧地址（BthPort 缓存）。脚本会再对 Intel 蓝牙 PnP 设备执行一次 WMI `Disable`/`Enable`，让 BthPort 重新读取控制器；刷新后地址变为 `BA:...`。

## 2. 开机自动重发

脚本：`restore-bt-address-on-boot.ps1`；计划任务：`BT-Address-Restore-AtBoot`（SYSTEM / AtStartup / 最高权限）。

**2026-12-28 19:56 首次开机失败（Confirmed）：**

- 现象：任务跑过，`LastTaskResult=1`，地址仍是 `B8:...`。
- 原因：wrapper 用 `& $script ... -Apply *>> bt-address-change-log.txt` 把输出重定向到脚本自己 `Write-Log` 的同一个 log。Windows PowerShell 5.1 先独占打开重定向目标，脚本第一次 `Add-Content` 就报 `file is being used by another process` 并退出。
- 修复：wrapper 不再重定向到同一文件；异常写入 `bt-address-restore-boot-error.log` 并 `exit 1`。

**第二个坑（Confirmed）：** PowerShell 5.1 下 `Get-CimInstance Win32_PnPEntity -Filter "DeviceID='USB\VID_8087&PID_0029\...'"` 因反斜杠匹配不到设备，WMI 刷新被跳过。改为：

```powershell
$pn = Get-CimInstance Win32_PnPEntity |
    Where-Object { $_.DeviceID -eq $bthDev.InstanceId } |
    Select-Object -First 1
```

**复测（2026-12-28 20:01）：** 重置回 `B8:...` 后手动 `Start-ScheduledTask`，`LastTaskResult=0`，地址恢复 `BA:...`。

## 3. BtAudioUtil 与 Equalizer APO 的冲突（Confirmed）

工具：Bluetooth Audio Utility 1.0.0.1（PasswordlessWin LLC，`C:\Program Files\Bluetooth Audio Utility\BtAudioUtil.exe`），用于调 AAC 码率 / SBC bitpool。

它写：

```
HKLM\SYSTEM\CurrentControlSet\Services\BthA2dp\Parameters
  AacOutputBitrate = 352000 (DWORD)
  Max Bitpool      = 76     (DWORD)
```

**冲突链路：**

1. BtAudioUtil 在应用某些设置时会调用 `DiUninstallDevice`，卸载 AirPods 的 A2DP BTHENUM 节点（`BTHENUM\{0000110B-...}_VID&0001004C_PID&2024\...40DA5C64C633...`）。
2. Windows 重新枚举后生成**新的渲染端点 GUID**。
3. Equalizer APO 1.2.1 把 APO 链写在该端点 GUID 的 `MMDevices\Audio\Render\{GUID}\FxProperties` + `SOFTWARE\EqualizerAPO\Child APOs\{GUID}` 上；旧 GUID 的绑定成为孤儿，Configurator 显示新端点未安装。

`setupapi.dev.log` 中 `cmd: "...\BtAudioUtil.exe"` 的卸载记录：12-18 03:33/03:40、12-23 16:17、12-28 19:47（两次）、20:07、21:07、12-29 01:11。

端点 GUID 变化（`Microsoft-Windows-Kernel-PnP/Configuration` Event 400，`audioendpoint.inf`）：

| 时间 | 端点 GUID |
|---|---|
| 12-28 19:47:34 | `{1a1533f3-...}` |
| 12-28 20:07:48 | `{171671c6-...}` |
| 12-28 21:07:12 | `{aab106ff-...}` |
| 12-29 01:11:22 | `{834ba497-...}` |

**但单纯切码率不重建节点（Confirmed，2026-12-29 02:39）：** 在 BtAudioUtil 里把 AAC 从 352 切到 256，只写 `AacOutputBitrate=256000`；端点 GUID 仍是 `{834ba497-...}`，`FxProperties` 的 pre/post 仍是 Equalizer APO，APO 未丢。测完已把值恢复为 352000。

## 4. 恢复脚本 restore-equalizerapo-on-airpods.ps1

脚本按设备实例路径匹配 AirPods A2DP 端点（`0000110B` + AirPods MAC，默认 `40DA5C64C633`，可用 `-DeviceAddress` 覆盖），写入 Equalizer APO 的注册表模板。

FxProperties：

| 值名 | 数据 |
|---|---|
| `{d04e05a6-...},5` | `{EACD2258-FCAC-4FF4-B36D-419E924A6D79}`（Pre-Mix） |
| `{d04e05a6-...},7` | `{EC1CC9CE-FAED-4822-828A-82A81A6F018F}`（Post-Mix） |
| `{d3993a3f-...},7` | MultiString `{C18E2F7E-933D-4965-B7D1-1EEF228D2AF3}` |

`Child APOs\{GUID}`：`PreMixChild={C9453E73-...}`、`{d04e05a6-...},5={C9453E73-...}`、`{d04e05a6-...},6={13AB3EBD-...}`、`{d04e05a6-...},7=!VALUE`、`PostMixChild=`、`AllowSilentBufferModification=false`、`Version=2`。

**权限坑（Confirmed）：** `MMDevices\Audio\Render\...` 的 ACL 只给 `BUILTIN\Administrators` `SetValue, ReadKey`，没有 `CreateSubKey`。用 `OpenSubKey(path, $true)` 会报 `Requested registry access is not allowed`；必须按所需权限打开：

```powershell
$fxw = $bk.OpenSubKey("$epPath\FxProperties",
    [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
    [System.Security.AccessControl.RegistryRights]::SetValue)
```

写入后重启 `Audiosrv` 与 `AudioEndpointBuilder`，端点无需重启即可加载 APO。

**验证（Confirmed，2026-12-29 02:18）：** 端点 `{834ba497-...}` state=1，pre=`{EACD2258-...}`，post=`{EC1CC9CE-...}`，Child APO 键存在；`audiodg` 重新启动并加载 `EqualizerAPO.dll`。

## 5. 自动恢复任务 EqualizerAPO-AirPods-AutoRestore

注册脚本：`register-equalizerapo-restore-task.ps1`（管理员运行）。

- 主体：SYSTEM，最高权限。
- 触发器：`Microsoft-Windows-Kernel-PnP/Configuration`，EventID 400，`DriverName='audioendpoint.inf'`。
- 动作：`powershell.exe -File restore-equalizerapo-on-airpods.ps1 -WaitSeconds 15`。
- 幂等：端点已带 Equalizer APO 时不改注册表、不重启服务。

XPath：

```
*[System[Provider[@Name='Microsoft-Windows-Kernel-PnP'] and EventID=400]]
  and *[EventData[Data[@Name='DriverName']='audioendpoint.inf']]
```

**已确认：** XPath 能匹配 2026-12-29 01:11:22 的历史端点事件；手动 `Start-ScheduledTask` 返回 0；任务状态 Ready。

**尚未确认（Unverified）：** 还没有在真实的 BtAudioUtil 重建节点过程中端到端观察过「自动触发 → 重绑 → 声音恢复」。下次用 BtAudioUtil 改 codec 开关（会重建节点的操作）时，应检查任务 `LastRunTime`、`equalizerapo-airpods-restore.log` 与端点 pre/post。

**已知代价 / 边界：**

- 触发条件是所有 `audioendpoint.inf` 的 400 事件（不只 AirPods）；脚本只在 AirPods A2DP 端点缺少 APO 时才动作。
- 动作里会重启音频服务，正在播放的声音会中断几秒。
- 端点 GUID 每次重建都会变，不要把本文中的 GUID 当成固定值。

## 6. 快速验证

- 端点 GUID / pre / post：`scripts/bluetooth/README.md` 的查询片段。
- AAC 码率：`Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\BthA2dp\Parameters' AacOutputBitrate`。
- 任务：`Get-ScheduledTaskInfo -TaskName EqualizerAPO-AirPods-AutoRestore`。
- APO 是否加载：`(Get-Process audiodg).Modules | Where-Object ModuleName -match Equalizer`。

## 7. 锁屏后 AirPods「断连」：MagicPods 的锁屏暂停（Confirmed）

症状：`Win+L` 锁屏后 AirPods 立即「断开」，听感上音乐停掉，解锁后要等它自己回来或手动重连。

原因不是蓝牙链路，而是 **MagicPods**（Store 版 `715AleksandrMaslov.MagicPods`，`MagicPodsService` 常驻）的 **Auto pause**：官方 changelog 写的是 “Auto-pause when headphones disconnected, **or the screen is locked**”，即锁屏会触发暂停播放。它同时也是 `BtAudioUtil.exe`（Bluetooth Audio Utility）的宿主，见第 3 节。

**判定方法（2026-12-31 实测，锁屏 100 s，1.5 s 采样）：**

| 采样点 | 锁屏前 | 锁屏 100 s 期间 | 含义 |
|---|---|---|---|
| `BTHENUM\{0000110B-...}\8&293008AE&0&40DA5C64C633_C00000000` 的 `CSConfigFlags` | `0` | 全程 `0` | A2DP 子设备一直「已连接」 |
| `BTHENUM\DEV_40DA5C64C633\...` 的 `CSConfigFlags` | `0` | 全程 `0` | 蓝牙设备本身没掉 |
| AirPods 渲染端点 `DeviceState` | `1`（ACTIVE） | 全程 `1` | 端点没变成 NOTPRESENT |
| `audiodg` 进程 / 累计 CPU | pid 6276，约 41 ms/s | pid 不变，158 656 ms → 163 281 ms（约 47 ms/s） | 锁屏期间声音仍在渲染 |

锁屏窗口内 `Microsoft-Windows-Kernel-PnP/Configuration` 与 System 日志的 Bth / Bluetooth 事件均为 **0 条**。结论：**链路从未断开，断的是播放。**

**处理：** MagicPods → 设置 → 关闭 **Auto pause**。关闭后锁屏 100 s 音乐继续播放、端点保持 ACTIVE（已实测）。

**边界与排除项：**

- 关掉 Auto pause 后，「耳机真的关机 / 走远时自动暂停」也一并失效（作者尚未把两个行为拆开，见 [issue #462](https://github.com/steam3d/MagicPods-Windows/issues/462)）。
- 不要因为这个症状去改 USB 选择性暂停或蓝牙网卡的「允许计算机关闭此设备」：本机 `MSPower_DeviceEnable` 本就是 False，USB 选择性暂停虽为启用但锁屏期间链路并未断开，两者都不是本次原因。
- 本机 `powercfg /a` 显示 S1 / S2 / S3 / 现代待机均不可用，不存在「睡过去把蓝牙睡了」的路径。
- 以后真怀疑掉线时，先看两个 `CSConfigFlags`：`1` = 设备真的不在；再看端点 `DeviceState=4` = 端点被移除；两者都正常但没声音，问题在应用层（MagicPods / 播放器 / 默认设备切换）。

## 8. 注意

- 改地址会作废所有已配对设备；只在你接受重新配对时做。
- 如果换 AirPods 或换蓝牙设备，改 `-DeviceAddress`（或脚本里的默认值）。
- 本文只记录 Windows 侧；macOS 侧配对库/keychain 见 Hackintosh 仓库的 `docs/Bluetooth.md`。
