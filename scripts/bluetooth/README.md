# scripts/bluetooth — 蓝牙地址 / AirPods / Equalizer APO

适用于本机 Lenovo Legion R7000 2020（82B6）+ Intel AX200 蓝牙（`USB\VID_8087&PID_0029`）+ Windows 11。
全部脚本需要**管理员 PowerShell**；改地址会作废所有已配对设备，见 [docs/windows-11/bluetooth-airpods-dualboot.md](../../docs/windows-11/bluetooth-airpods-dualboot.md)。

| 脚本 | 用途 | 说明 |
|---|---|---|
| `change-bt-address-0xfc31.ps1` | 用 Intel 私有 HCI `0xFC31` 改蓝牙 public address | 默认 dry run；加 `-Apply` 才下发，并做 WMI Disable/Enable 刷新 BthPort |
| `restore-bt-address-on-boot.ps1` | 开机重发 `BA:9A:2A:55:E6:7C` | 计划任务 `BT-Address-Restore-AtBoot` 以 SYSTEM 调用 |
| `restore-equalizerapo-on-airpods.ps1` | 把 Equalizer APO 绑定到当前 AirPods A2DP 端点 | 幂等：已装则不动；缺失时写 FxProperties + Child APOs 并重启音频服务 |
| `register-equalizerapo-restore-task.ps1` | 注册 `EqualizerAPO-AirPods-AutoRestore` | 监听 `audioendpoint.inf` Event 400，自动重绑 APO |

## 快速用法

```powershell
# 1) 看当前地址 / 目标地址（dry run）
.\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C

# 2) 真正改地址（会作废所有配对）
.\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C -Apply

# 3) 手动恢复当前 AirPods A2DP 端点的 Equalizer APO
.\restore-equalizerapo-on-airpods.ps1

# 4) 只检查、不写注册表不重启服务
.\restore-equalizerapo-on-airpods.ps1 -WhatIf

# 5) 注册自动恢复任务
.\register-equalizerapo-restore-task.ps1
```

## 查询当前 AirPods A2DP 端点与 APO 绑定

```powershell
$bk = [Microsoft.Win32.RegistryKey]::OpenBaseKey(
    [Microsoft.Win32.RegistryHive]::LocalMachine,
    [Microsoft.Win32.RegistryView]::Registry64)
$root = $bk.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render')
foreach ($g in $root.GetSubKeyNames()) {
    $ek = $root.OpenSubKey($g)
    $pk = $ek.OpenSubKey('Properties')
    if (-not $pk) { continue }
    $dev = [string]$pk.GetValue('{b3f8fa53-0004-438e-9003-51a46e139bfc},2')
    if (($dev -match '0000110B') -and ($dev -match '40DA5C64C633')) {
        $fx = $ek.OpenSubKey('FxProperties')
        $pre = [string]$fx.GetValue('{d04e05a6-594b-4fb6-a80d-01af5eed7d1d},5')
        $post = [string]$fx.GetValue('{d04e05a6-594b-4fb6-a80d-01af5eed7d1d},7')
        [pscustomobject]@{ Guid = $g; State = $ek.GetValue('DeviceState'); PreMix = $pre; PostMix = $post }
    }
}
# 期望：PreMix = {EACD2258-...}，PostMix = {EC1CC9CE-...}
```

## 计划任务

- `BT-Address-Restore-AtBoot`：SYSTEM / AtStartup，运行 `restore-bt-address-on-boot.ps1`。
- `EqualizerAPO-AirPods-AutoRestore`：SYSTEM，事件触发 `Microsoft-Windows-Kernel-PnP/Configuration` EventID 400 + `DriverName='audioendpoint.inf'`，运行 `restore-equalizerapo-on-airpods.ps1 -WaitSeconds 15`。

注册自动恢复任务：

```powershell
.\register-equalizerapo-restore-task.ps1
# 或指定脚本路径
.\register-equalizerapo-restore-task.ps1 -ScriptPath 'D:\path\to\restore-equalizerapo-on-airpods.ps1'
```

## 注意

- 端点 GUID 每次 BtAudioUtil 重建 A2DP 节点都会变；不要写死。
- 自动恢复任务会重启 `Audiosrv` / `AudioEndpointBuilder`，声音会中断几秒。
- 换 AirPods 时用 `-DeviceAddress` 指定新的设备地址（默认 `40DA5C64C633`）。
- `BtAudioUtil` 单纯切码率（AAC 352↔256）只写 `HKLM\SYSTEM\CurrentControlSet\Services\BthA2dp\Parameters`，不重建节点；只有会重建节点的操作才需要自动恢复。
