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
- ~~查“网卡驱动是坏的”~~ → 已定位并落盘修复（见下节），待重启验证。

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

### KMDF 1.31 套件（替换原 1.13）— 2026-12-24 19:54 已回退，见文末（原记录作废）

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

- 目标配置（用户 18:02）：`Discrete + CSM 关`，内屏+外屏都亮。GTX 1650 Code 43 仍未解决（T1/P0）；E-W81-OPT 已落盘待验；网卡/蓝牙与显卡模式无关。

### 2026-12-23 17:0x — Code 43 证据补充（只读检查）

- G: 最近一次启动 12-22 18:25（Hybrid：`1002:1636` 与 `10DE:1F99` 两个 PCI 设备都在）：System 里 nvlddmkm 只有 3 条安装记录（17:11 SCM 7045 / UserPnp 20003，18:20 UserPnp 20003），**无 Kernel-PnP 219 加载失败**；setupapi 最近的 problem 是 Netwtw10 `0x27` 与 ibtusb `0x25`（不是 GPU）→ Hybrid 下 nvlddmkm 能加载，与“设备管理器显示正常”一致。
- Kernel-PnP Configuration 里 10DE 只有 10FA 音频的 400/410，没有 GPU 的 411；Enum 设备键当前无 `Problem` 值（Hybrid 正常态）。
- 结论：Code 43 只在 Discrete（GPU 接管内屏）时出现，当前 G: 日志未保留 411/ProblemStatus → 需在 `Discrete + CSM 开` + 外接屏进系统后重采（T1 步骤）。


## 2026-12-23 17:5x — E-W81-OPT：按 Win7 的 Optimus 安装态改 G:（新线索，已落盘，待重启）

- 发现（Confirmed）：G: 的 oem2.inf（475.14 nvlai，sha256 e5ba…）在 `[NVIDIA_Devices.NTamd64.6.3]` 把 1F99.3A43 指到 **Section018（MSHybrid 节）**：NvSupportMSHybrid=1 + EnableMsHybrid=1 + EnableCoproc=2，无 nvpciflt、无 NVSupportOptimus；Win7 的 6.1 是 **Section019（Optimus 节）**：NVSupportOptimus=1、NVBusUpperFilter=nvpciflt、带 nvpciflt.sys、无 EnableMsHybrid。Win7 H: 有 nvpciflt 服务 + 1022:1633 桥 UpperFilters=nvpciflt + {4532C9EB…} class；G: 完全没有。这与「Win7 Hybrid 外接正常 / Win8.1 Hybrid 外接不枚举」完全对应。
- 已执行（备份 `D:\Files\System\BIOS Rescue\G-SYSTEM-backup-20261223-before-optimus.bin`，10,747,904 B）：
  - 删 class 0000 `EnableMsHybrid`（原 1）→ 与 Win7 一致无此值；`InfSection` Section018→Section019（记号）。
  - 新建 `ControlSet001\Services\nvpciflt`：Type=1, Start=0, ErrorControl=0, ImagePath=`system32\DRIVERS\nvpciflt.sys`。
  - 新建 `ControlSet001\Control\Class\{4532C9EB-FEF9-43AC-83DA-D5DE1F9A2BFF}`：Class=nvpciflt, NoDisplayClass=1, NoUseClass=1。
  - 给 `ControlSet001\Enum\PCI\VEN_1022&DEV_1633&SUBSYS_382B17AA&REV_00\3&2411e6fe&0&09\UpperFilters` 设 REG_MULTI_SZ=`nvpciflt`。
  - 复制 `DriverStore\FileRepository\nvlai.inf...\nvpciflt.sys` → `G:\Windows\System32\drivers\nvpciflt.sys`（42,536 B，sha256 76f8a08d…）。
- 待验证：重启 Win8.1（目标配置 Discrete + CSM 关，18:02）看内屏/外接是否亮、Code 43 是否消失。回滚：SYSTEM 备份覆盖回去 + 删 drivers\nvpciflt.sys。

---

## 2026-12-23 18:02 用户明确要求（最高优先级，修正此前“先 Hybrid”的临时指引）

**最终目标 = 独显直连（Discrete）+ CSM 关（纯 UEFI）下，内屏 + 外屏 都亮；Win8.1 和 Win10 也一样。**
- 用户原话：「win7是hybrid 开csm 内屏走核显才能亮 外屏也能走独显亮 我的需求是独显直连 且不开csm两个屏都能亮 win8.1和win10也要能这样」
- 此前任何“先切 Hybrid / 或 Discrete+CSM 开”的指引只是临时定位手段，**不是验收标准**；已把 D:\ 四份指引改写为以该目标配置为准。
- 对 Win8.1 E-W81-OPT 的验证：直接按 Discrete + CSM 关 试；若黑屏：长按电源回 Win11。
- 对 Win7：CSM 关启动 = Win7 ESP（I:）上的魔改 bootmgfw.efi（固件启动项 {3cff417e…} → partition=I:；**不是 UefiSeven**）；看 Discrete 下双屏是否都亮、GTX 1650 是否正常。
- 对 Win10：VHDX 本来就是 UEFI 启动（CSM 无关）+ Discrete，本就在目标配置。


## 2026-12-23 18:3x — 驱动文件/签名核对（只读，Confirmed）

- `G:\Windows\System32\drivers\nvlddmkm.sys` = 37,172,648 B，SHA-256 `b4fa31c2429dbb0f5215e1406729cd28bbce6be83195e5bef3a5e58e00325550`，版本 30.0.14.7514；`Get-AuthenticodeSignature` = **UnknownError**，签名者 `CN=Riolin Limited`（不是 NVIDIA 原签）。
- 同哈希也在 `G:\Windows\System32\DriverStore\FileRepository\nvlai.inf_amd64_02c58f39e8d25124\nvlddmkm.sys`。
- 对照本地 475.14 包：
  - `NVIDIA-475.14-Expanded-Display\nvlddmkm.sys` / `NVIDIA-475.14-Win7-expanded\Display.Driver\nvlddmkm.sys` = 37,177,912 B，SHA-256 `0d26db0c…`，Valid（CN=NVIDIA Corporation）→ 与 H: 当前相同，**G: 不是这一份**。
  - `Win81-Drivers\01-GPU-NVIDIA-475.14\Extracted\Display.Driver\nvlddmkm.sy_` 用 `expand` 展开 = 37,177,912 B / `0d26db0c…` / Valid NVIDIA（同上）。
  - `dartraiden-475.14\package\Display.Driver\nvlddmkm.sy_` 展开 = 37,177,760 B / `520de39b…`，UnknownError，签名者 `CN=Atheros Communications Inc.`（dartraiden 重签）→ 也不是 G: 当前。
- `nvpciflt.sys`：G: 与 H: 均为 42,536 B，SHA-256 `76f8a08d…`，30.0.14.7514，Valid NVIDIA。
- 结论：**G: 当前 nvlddmkm.sys 与 nvlai 原包 / dartraiden 包都不一致（Riolin Limited 重签）**，来源待确认（可能是历史 Canonkong/其它重签变体，Unverified）；已记哈希备查。


## 2026-12-23 19:0x — 已把 G: nvlddmkm.sys 换回 NVIDIA 原签 475.14（已落盘，待重启）

- 起因：18:3x 核对发现 G: 的 `nvlddmkm.sys` 是 `CN=Riolin Limited` 重签版（37,172,648 B / `b4fa31c2…` / UnknownError，证书 2018-12-20~2019-12-15，issuer VeriSign Class 3 Code Signing 2010 CA，thumbprint `C4CF830A5427C34CD7016697F409C7EF1EBC8AC1`）；`G:\Windows\INF\setupapi.dev.log` 12-22 17:11 与 18:20 两次 DiInstallDevice 都记录 `! sig: Error 0x800b0109 ... VerifyTrustFailed`。
- PE 逐节对比（Confirmed）：Riolin 版 32 个节与原版 475.14（`NVIDIA-475.14-Expanded-Display\nvlddmkm.sys`，37,177,912 B / `0d26db0c…` / Valid CN=NVIDIA Corporation）**逐字节相同（section diff = 0）**；只有 PE 头 checksum、Security Directory Size（5032 vs 10296）与签名不同，文件差 5,264 B。→ 它是同一 475.14 二进制的重签名副本，**没有代码补丁**（对比：dartraiden `nvlddmkm.sy_` 展开 37,177,760 B / `520de39b…` 有 `_KTEXT` 2 字节差异 + CN=Atheros，是代码改版）。
- 来源：`G:\Program Files\NVIDIA Corporation\Installer2\Display.Driver.{5277DFDF-C83C-47B1-8CA9-BA63C6F260C7}\nvlddmkm.sy_`（25,263,349 B）展开即 Riolin 版（`b4fa31c2…`）。
- 已执行替换（备份 `G:\NVIDIA-Backup-20261223\drivers-nvlddmkm.sys.riolin`、`driverstore-nvlddmkm.sys.riolin`，均 37,172,648 B / `b4fa31c2…`）：
  - `G:\Windows\System32\drivers\nvlddmkm.sys` → 原签 `0d26db0c…4876b`（37,177,912 B，Valid CN=NVIDIA Corporation）。
  - `G:\Windows\System32\DriverStore\FileRepository\nvlai.inf_amd64_02c58f39e8d25124\nvlddmkm.sys` → 同一原签文件（SYSTEM 任务复制；普通写权限不足）。
- 佐证（Confirmed 19:0x）：G: nvlai DriverStore 目录 74 个文件与 475.14 原包比对 **72/72 哈希一致、0 差异、0 缺失**（排除 nvlai.inf/nvlai.pnf）；`NV_DISP.CAT` = 1,372,389 B / `98036486…` Valid NVIDIA（与 H: 同哈希）；`oem2.inf` CatalogFile=`NV_DISP.CAT`。G: System32 + DriverStore 共 86 个 nv*.dll/sys 扫描，12 个 UnknownError 全部是 `CN=NVIDIA Corporation-PE-Prod-Sha1` 的 NVAPI/UMD DLL，哈希与原包一致。
- 待验证：重启 8.1（目标配置 Discrete + CSM 关；E-W81-OPT 已在盘）看 GTX 1650 是否还 Code 43、内/外屏是否亮。回滚 Riolin 版：把两个备份文件复制回原路径。

---

## 2026-12-24 19:54 — 回退错误的 KMDF 1.31 套件 → 历史 WDI-win8 方案（已落盘，待重启验证）

- **Confirmed（12-24 17:45 手机照片）**：UEFI Windows Boot Manager 在 `\Windows\system32\drivers\Wdf01000.sys` 报 `0xc0430007`（STATUS_SECUREBOOT_FILE_REPLACED）。 照片见 `docs/evidence/2026-12-24-win8.1-wdf01000-0xc0430007.jpg`。12-23 15:32 落盘的 KMDF 1.31.19041.1151 套件（Wdf01000 830,024 / 52665a4c…，CN=Henan Pushitong，UnknownError）不能用于 Win8.1 整套替换。该套件只适用于 Win7（见 windows-7-installation.md）。
- **已回滚（19:54）**：`Wdf01000.sys` ← 886,552 B / `2e9e9ed1…`（1.15.10240.19624，Valid Microsoft）；`WdfLdr.sys` ← 60,224 B / `6493f0c8…`（1.13.9600.16384，Valid）；`WppRecorder.sys` ← 23,392 B / `3390dd32…`（6.3.9600.16384，Valid）；删除 `SleepStudyHelper.sys`。保留 WDI-win8 的 `ndis.sys` 1,128,000 / `9cd2be47…`（10.0.9926.0）、`wdiwifi.sys` 955,968 / `5c6b9c18…`（10.0.19041.488）、`Netwtw10.sys` 4,946,512 / `fe62be3e…`（22.150.0.3）；`NdisImPlatform` Start=4 保留。旧 1.31 四件归档 `G:\KMDF-1.31-Henan-Backup-20261224\`（Wdf01000 830,024 / 52665a4c…；WdfLdr 61,512 / 7c9e23a3…；WppRecorder 46,152 / a930e5dc…；SleepStudyHelper 40,520 / bcac20a8…）；来源备份 `G:\WDF-Backup-20261223\`。
- **静态验证（Confirmed）**：对 G: ntoskrnl 2,449 导出，Wdf01000 1.15（199 ntoskrnl + 2 WDFLDR）、WdfLdr 1.13、WppRecorder 6.3、ndis 10.0.9926.0、wdiwifi 10.0.19041.488、Netwtw10 22.150.0.3 全 0 缺失；G: 无驱动导入 SLEEPSTUDYHELPER。此即历史 VHDX 部署（Reports 12/13/22）的 WDI-win8 方案：只替换 ndis / Wdf01000 / WdiWiFi 三件，WdfLdr 1.13 / WppRecorder 6.3 用 Win8.1 原配。
- **状态**：回滚落盘 Confirmed；能否进桌面 Unverified，待按 Discrete + CSM 关 重启验证。12-23 的 E-W81-OPT 与 19:0x 的 nvlddmkm 原签恢复未动。

## 2026-12-25 05:55 — 回滚后首次启动验收（verify-win81.txt，Confirmed）

- 启动成功（verify-win81.txt 05:55:08 生成）；驱动版本：Wdf01000 1.15.10240.19624 / WdfLdr 1.13.9600.16384 / WppRecorder 6.3.9600.16384 / ndis 10.0.9926.0 / wdiwifi 10.0.19041.488 / Netwtw10 22.150.0.3 / SleepStudyHelper MISSING。
- Wi-Fi：Intel(R) Wi-Fi 6 AX200 160MHz status=OK err=0；wdiwifi Running、Netwtw10 Running、Netwtw10 7010 miniport init 成功 → 驱动层恢复（Confirmed）。
- 蓝牙：英特尔(R) 无线 Bluetooth(R) status=Error err=10（未解）。
- GPU：NVIDIA GeForce GTX 1650 status=Error err=43；class0000 InfSection=Section019、nvlddmkm 服务 Stopped、nvpciflt Running、screens=1 640x480、iGPU present=False → E-W81-OPT 无效（Confirmed）。
