# Windows 7 SP1 x64 安装/驱动状态

## 当前状态（2026-12-23）

- 位置：WD SN570 的 H:（26.3 GB）。
- 启动：西数盘独立 ESP（I:）+ Win7 bootmgfw（见 `bios-uefi-csm.md`）。
- 系统：6.1.7601.28116（`ntoskrnl.exe`），acpi.sys 6.1.7601.24056（Rireki patch），stornvme 6.1.7601.23403 存在。
- 驱动（DISM 实盘 12-23）：oem17 c7372507（AMD Vega7 27.20.20911.1001）、oem31 nvlai（NVIDIA 475.14 30.0.14.7514）、oem32 nvhda 1.3.38.60、oem19 netwtw08-5（24.20.2.1）、oem28 ibtusb 22.120.0.3、oem18 amdfendr 等。

## 关键步骤（已确认）

1. **ACPI 0xA5**：使用 Rireki/Win7_ACPI_Patch 的修改版 `acpi.sys` 6.1.7601.24056（331,840 B）替换 `C:\Windows\System32\drivers\acpi.sys`。备份 `acpi.sys.orig`。→ 0xA5 解决。
2. **0x7B**：NVMe 启动驱动/CDD 配置。历史问题：CDD `PCI#CC_010802` 指向 Samsung `secnvme` 导致启动设备不可用；改为 stornvme（或当前镜像使用的 IaNVMe）并确保 Boot Start。→ 可启动。
3. **AMD Vega 7**：安装 `AMD Radeon-iCafe 21.11.1-Win7-64Bit-APU-Fix4`（C7372507.INF 补 `PCI\VEN_1002&DEV_1636&SUBSYS_3A3F17AA&REV_C6` 克隆行）。→ 完整硬件加速（Confirmed）。
4. **NVIDIA GTX 1650**：安装 475.14 nvlai（改 INF 加 `SUBSYS_3A4317AA`）→ Hybrid 下可工作，可扩展外屏（Confirmed）。
5. **no-CSM**：I: ESP 的 **魔改 EFI**（`I:\EFI\Microsoft\Boot\bootmgfw.efi` / `bootx64.efi`，811,520 B，11.1.7601.27515，字节相同 SHA-256 `f87ea036…`，NotSigned）→ 关 CSM 可启动（**用户确认 12-23：CSM 关启动就是这个魔改 EFI，不是 UefiSeven**；文件已归档 `boot/efi/win7-esp/`，改动点 Unverified）。

## 结果矩阵（Confirmed）

| 模式 | 内屏 | 外屏 | 备注 |
|---|---|---|---|
| Hybrid | 正常 | 正常，可扩展 | AMD + NVIDIA 都装好 |
| Discrete | 黑屏 | 正常亮 | 未解决 |

## 未解决

- Discrete 内屏黑。
- 2026-12-23 18:05 已备 E-W7-DESK（见下），待重启验证。
- 0xA5/0x7B 的具体文件级记录见 `acpi-compatibility.md` / `nvme-storage.md`。

## 2026-12-23 15:xx 追加修复（已落盘，待重启验证）

> **2026-12-24 20:1x 更正：本节 12-23 的蓝牙 `LowerFilters=ibtusb`/证书链内容已全部回退；Wi-Fi registry 值保留，WDF/WDI 原配未动。见文末。**

### Wi-Fi

- `ControlSet001/002\Control\Class\{4d36e972-...}\0003`：`WirelessMode=63`、`ChannelMaskBand52=0xFFFFFFFF`、`ChannelMaskBand52J=0xFFFFFFFF` 已写入并回读确认。

### 蓝牙（ibtusb 未被安装 → 手动挂 LowerFilters）

- 根因（Confirmed）：`setupapi.dev.log` 22:30:08 `ibtusb.inf` 目录校验 `0x80096002` 失败 → 退回 `bth.inf` 的通用 BTHUSB；设备 `ConfigFlags=1`、无 LowerFilters，ibtusb 从未挂上。
- 修复（SYSTEM 任务，备份 `D:\Files\System\BIOS Rescue\H-SYSTEM-backup-before-btfix.bin`）：
  - 设备键 `Enum\USB\VID_8087&PID_0029\6&296dcd8d&0&3`：`ConfigFlags=0`、`Service=BTHUSB`、`LowerFilters=['ibtusb']`。
  - `ibtusb.sys`（1,085,008 B）从 `H:\Windows\System32\unknown\` 复制到 `H:\Windows\System32\drivers\ibtusb.sys`。
  - `ControlSet001/002\Services\ibtusb`：`ImagePath` → `System32\drivers\ibtusb.sys`，Start=3，Group=PNP Filter。
  - 证书链：向 `SOFTWARE\Microsoft\SystemCertificates\Root` 导入 USERTrust RSA Root（2B8F1B57…）；`CA` 导入 Sectigo RSA Code Signing CA（94C95DA1…）与 Sectigo RSA Time Stamping CA（02D65B95…）。
- 驱动全量导入扫描（318 个 .sys）：0 处缺口（Confirmed）。

### 重启后自动验收（2026-12-23 16:4x）

- 已把 `scripts/verify-after-reboot/verify-win7-wifi-bt.ps1` 复制到 `H:\Windows\Temp\`。
- 已在 H: `SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce` 写入 `VerifyWiFiBT` = `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Windows\Temp\verify-win7-wifi-bt.ps1"` → 登录后自动生成 `C:\Users\Administrator\verify-win7.txt`。

### 16:4x — ControlSet002 同步

- 发现 H: 的 `ControlSet002`（LastKnownGood）里蓝牙设备键仍是 `ConfigFlags=1` 且无 `LowerFilters`；已用 SYSTEM 任务补写 `LowerFilters=['ibtusb']`、`ConfigFlags=0`（ControlSet002 的 `ibtusb` ImagePath 已正确）。回读确认。

### 16:4x 导入闭包复核（Confirmed）

- `Wdf01000`/`WdfLdr`/`WppRecorder`/`SleepStudyHelper` 与 Win8.1 同一套；`ibtusb.sys`（44 ntoskrnl / 6 WPPRECORDER / 4 WDFLDR）、`ndis.sys`（268 ntoskrnl / 1 HAL / 13 NETIO）全部可解析 → OK。

### 验收前置（BIOS）

- 目标配置（用户 18:02）：`Discrete + CSM 关`，内屏+外屏都亮。`Discrete 内屏黑、外屏亮` 仍未解决（T3/P1）；E-W7-DESK 已备好待重启验证。

### 2026-12-23 17:0x — Discrete 内屏黑的现有日志边界（只读检查 H:）

- H: 最近启动（12-22 22:47）为 Hybrid：`1002:1636`→`{4d36e968}\0000`（amdkmdag）、`10DE:1F99`→`{4d36e968}\0002`（nvlddmkm）都在；两设备的 Enum 键无 `Problem` 值。
- System 里 nvlddmkm 只有 2 次安装记录（12-22 10:47 与 12:49 SCM 7045 + UserPnp 20003），**无 Kernel-PnP 219 / 无 nvlddmkm 失败事件** → Hybrid 下 nvlddmkm 正常加载。
- Discrete 内屏黑那次的现场（eDP 输出/backlight/GOP）没有留在当前日志里 → 需在 Discrete + CSM 开、接外接屏进系统后重采（T3 步骤）。

---

## 2026-12-23 18:02 用户明确要求（最高优先级，修正此前“先 Hybrid”的临时指引）

**最终目标 = 独显直连（Discrete）+ CSM 关（纯 UEFI）下，内屏 + 外屏 都亮；Win8.1 和 Win10 也一样。**
- 用户原话：「win7是hybrid 开csm 内屏走核显才能亮 外屏也能走独显亮 我的需求是独显直连 且不开csm两个屏都能亮 win8.1和win10也要能这样」
- 此前任何“先切 Hybrid / 或 Discrete+CSM 开”的指引只是临时定位手段，**不是验收标准**；已把 D:\ 四份指引改写为以该目标配置为准。
- 对 Win8.1 E-W81-OPT 的验证：直接按 Discrete + CSM 关 试；若黑屏：长按电源回 Win11。
- 对 Win7：CSM 关启动 = Win7 ESP（I:）上的魔改 bootmgfw.efi（固件启动项 {3cff417e…} → partition=I:；**不是 UefiSeven**）；看 Discrete 下双屏是否都亮、GTX 1650 是否正常。
- 对 Win10：VHDX 本来就是 UEFI 启动（CSM 无关）+ Discrete，本就在目标配置。

## 2026-12-23 18:05 — Win7 下一实验 E-W7-DESK：换 nv_dispi 桌面节（已备好，等重启）

- 背景：Win7 已装的 475.14 **nvlai** 走 Section019（Optimus 节，NVSupportOptimus=1/nvpciflt）→ Hybrid 正常，Discrete 内屏黑外屏亮。
- 假设：Discrete（无 iGPU）下 Optimus 节不点内屏。改试 **nv_dispi 桌面节**（无 Optimus 标记，Section186 = 1F0A 桌面 GTX 1650 同款节）→ 也许能把 dGPU 当普通桌面显卡驱动内屏。
- 已做：dartraiden 475.14（已加 1F99.3A43 四行→Section186）包复制到 `H:\NVIDIA-475.14-desktop`（1.53 GB）；H: SOFTWARE RunOnce 加 `NVIDIA475DesktopInstall = H:\NVIDIA-475.14-desktop\setup.exe -s -clean -noreboot`（下一次登录自动装）。
- 注意：Win7 自带 dism 之前无法用（0xc150003a）；走 setup.exe 同 report 40 的 nvlai 安装办法。
- 若 setup 不生效或不安装：下次启动后看 `C:\Windows\Temp\verify-win7.txt` 的 displayclass/Devices。

### 2026-12-23 18:1x — Win7 CSM 关启动链核对（魔改 EFI，不是 UefiSeven）

- **用户确认**：Win7 关 CSM 的启动 = Win7 ESP（I:）上的魔改 EFI，**不是 UefiSeven**。
- I: 文件：`I:\EFI\Microsoft\Boot\bootmgfw.efi` 与 `I:\EFI\Boot\bootx64.efi` 字节相同（811,520 B，SHA-256 `f87ea036c2972154d00da56be4664979ceab4d54bae4f10cba5320641df92e90`）；VersionInfo 11.1.7601.27515（win7sp1_ldr_escrow.241212-0631），Microsoft Boot Manager，OriginalFilename=bootmgr.exe；`Get-AuthenticodeSignature` = **NotSigned**；PE security directory VA=0/Size=0。
- `.bak`（两者）= 2,855,368 B，Win11 原版（10.0.26100.30227，Valid，SHA-256 `d8ee3eb9…`）。
- 对照 `H:\Windows\Boot\EFI\bootmgfw.efi` = 745,392 B，6.1.7600.16385（win7_rtm.090713-1255），Valid，SHA-256 `0b04ccd7d518d8bb81429f4468781bd53edd3a0d4a269a4759f6138004c5d626` → 不是同一个文件。
- S:/I: 均无 UefiSeven 文件/目录；I:/S: BCD 都没有 UefiSeven 条目。固件项 `{3cff417e-fe29-11f1-afb2-806e6f6e6963}` → partition=I:，path `\EFI\Microsoft\Boot\bootmgfw.efi`。CSM 开走 S: BCD 的 `Windows 7 (CSM)` `{8e7b69ec-637b-43fe-aebb-ecc41bd5536e}` → H:。
- 已归档：仓库 `boot/efi/win7-esp/`（bootmgfw.efi、bootx64.efi、BCD-I-enum.txt、BCD-S-enum.txt、README.md）。
- **H: 残留 UefiSeven 时代组件**：`u7gop.sys`（11,704 B，SHA-256 0c49127e…）、`u7kbd.sys`（12,216 B，SHA-256 6b68b7d5…，签名 Valid）；`ControlSet001\Services\u7gop`（Start=0, Group Video Init）、`Services\u7kbd`（Start=0, Group Extended Base）仍在。`H:\Windows\ntbtlog.txt`（UTF-16，写入 12-22 16:58）里 u7gop/u7kbd 各 19 次 `Loaded driver`、nvlddmkm/nvpciflt 15 次、amdkmdag 11 次。暂未动，是否影响 Discrete 内屏待验证。


### 2026-12-23 18:3x — 驱动文件哈希/签名核对（只读，Confirmed）

- `H:\Windows\System32\drivers\nvlddmkm.sys` = 37,177,912 B，SHA-256 `0d26db0cc28283415060b7ab5506fa7ae45e5d09201692ddb33e1ec828c4876b`，版本 30.0.14.7514，`Get-AuthenticodeSignature` = Valid（CN=NVIDIA Corporation）。
- 与本地包一致：`Downloads\Prepared\NVIDIA-475.14-Expanded-Display\nvlddmkm.sys`、`NVIDIA-475.14-Win7-expanded\Display.Driver\nvlddmkm.sys`、以及 `Win81-Drivers\01-GPU-NVIDIA-475.14\Extracted\Display.Driver\nvlddmkm.sy_` 展开结果（同哈希）→ 即 475.14 notebook `nvlai` 原包驱动。
- `H:\Windows\System32\drivers\nvpciflt.sys` = 42,536 B，SHA-256 `76f8a08d…`，30.0.14.7514，Valid NVIDIA。
- 对照：dartraiden 475.14（E-W7-DESK 包，`H:\NVIDIA-475.14-desktop\Display.Driver\nvlddmkm.sy_`）展开为 37,177,760 B / `520de39b…`，UnknownError / CN=Atheros Communications Inc. → 装完会替换当前文件（预期）。

---

## 2026-12-24 20:1x — 12-23 蓝牙盲试回退 + 事实更正（已执行）

- **已回退（SYSTEM 任务，备份 `D:\Files\System\BIOS Rescue\H-SYSTEM-backup-20261224-before-btrevert.bin` / `H-SOFTWARE-backup-20261224-before-btrevert.bin`）**：设备键 `Enum\USB\VID_8087&PID_0029\6&296dcd8d&0&3`（ControlSet001/002）删 `LowerFilters`、`ConfigFlags=1`、`Service=BTHUSB`；`Services\ibtusb` ImagePath 回 `system32\unknown\ibtusb.sys`；删 `H:\Windows\System32\drivers\ibtusb.sys` 副本（12-23 15:44 创建，1,085,008 B / `603638db…`）；删 SOFTWARE 证书 `Root\2B8F1B57…`、`CA\94C95DA1…`、`CA\02D65B95…`。撤 H: SOFTWARE RunOnce `NVIDIA475DesktopInstall`（E-W7-DESK 暂停，包仍 `H:\NVIDIA-475.14-desktop`）；只读 `VerifyWiFiBT` 保留。
- **保留**：`WirelessMode=63`、`ChannelMaskBand52/52J=0xFFFFFFFF`（ControlSet001+002）。
- **事实更正（Confirmed，USN journal）**：H: 的 Wdf01000/WdfLdr/WppRecorder/SleepStudyHelper/WdiWiFi/ndis 最后写入 12-22 10:48–10:49，Netwtw10 12-22 10:49，**12-23 无 WDF/WDI/NDIS/Netwtw 写入**；ntbtlog 12-22 16:58 已显示加载 → 是 12-22 的 Win7 Wi-Fi 原配（Canonkong WDI 回移植），不是 12-23 新增的破坏源，**未动，也不得换 WinSxS 的微软 1.11/1.9（会断 Wi-Fi）**。12-23 只改了 `WirelessMode` 与蓝牙实验。
- **Win7 蓝牙**：公开无 8087:0029 的 Win7 成熟方案（Intel 官方 Win7 最高 21.40.5 不含该 ID）→ 停止盲试，设备保持通用 BTHUSB（未解决）。
- **状态**：回退落盘 Confirmed；重启验证 Unverified。

## 2026-12-26 — 启动恢复确认

- 用户 12-27 告知「win7 能进了」；System.evtx 12-26 17:04–17:08 有正常登录/关机活动 → 12-24 回退后的 Win7 可启动（Confirmed）。
- 其余问题依旧（用户 12-27）。
