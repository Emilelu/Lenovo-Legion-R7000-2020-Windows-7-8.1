# 02 — 最有价值的五项研究任务 + 分步实验计划

> 原则：每次实验只改一个变量；每个结论写来源/版本/硬件 ID/验证状态；不把推测写成实测。

## T1（P0）— Win8.1：GTX 1650 Mobile（10DE:1F99）Code 43 与外部显示器不枚举

**为什么最值钱**：Win8.1 下 dGPU 是本项目唯一完全未解的核心显示问题（Code 43 且 HDMI/DP 不枚举）。

**要回答**
- Code 43 是驱动初始化失败、WDDM 版本不匹配、VBIOS/GOP 还是 ACPI 电源/供电问题？
- 为什么 Hybrid 下设备管理器“正常”却外接不枚举（与显示路由矛盾？）
- 475.14 的 Turing 支持是否真的覆盖 TU117M？有没有比 475.14 更适合 Win8.1 的社区分支？
- 有没有其他 10DE:1F99 Win8.1 成功案例？

**先做的取证**
1. Win8.1 系统日志：`wevtutil qe System /q:"*[System[Provider[@Name='nvlddmkm']]]" /f:text /c:30`；`Display`、`Kernel-PnP`。
2. `C:\Windows\INF\setupapi.dev.log` 中 GTX 1650 安装记录。
3. 设备属性 → 状态（Code 43 的完整文本）、`ProblemStatus`、`DEVPKEY_Device_ProblemCode`。
4. GPU-Z 读 VBIOS；`nvidia-smi` 是否可用。
5. 比较：Discrete+CSM 开 vs 关；Hybrid；仅装 iGPU / 仅 dGPU。

**单变量实验顺序**
- E1：Clean Win8.1 + 原版 475.14（仅 nv_dispi INF 加 ID）→ 记录 Code 43/日志。
- E2：只替换 nvlddmkm.sys 为社区补丁（Canonkong 475.14）→ 已确认无效，不重复。
- E3：换其他分支（如 472.12/473.81 或 dartraiden 重签名包）——必须先查作者说明再试。
- E4：检查 CSM/Discrete 组合下的 Device 状态差异，记录同一驱动。
- E5：若 Code 43 消失但外接仍不枚举 → 转向显示拓扑/驱动输出端（不归因 Vega7）。
- **E-W81-OPT（12-23 17:50 已落盘，待重启）**：475.14 nvlai 的 `NTamd64.6.3` 走 **Section018（MSHybrid）**（`NvSupportMSHybrid=1` + `EnableMsHybrid=1`，无 nvpciflt），6.1 才走 **Section019（Optimus）**；已按 Win7 安装态给 G: 补 `Services\nvpciflt`(Start0)、`Class\{4532C9EB...}`、1022:1633 桥 `UpperFilters=nvpciflt`、`nvpciflt.sys`（42,536 B / 76f8a08d…），删 class0000 `EnableMsHybrid`、`InfSection→Section019`；备份 `G-SYSTEM-backup-20261223-before-optimus.bin`。
- **驱动文件核对（18:3x）**：G: 当前 `nvlddmkm.sys` = 37,172,648 B / `b4fa31c2…` / UnknownError / CN=Riolin Limited，与 nvlai 原包（37,177,912 B / `0d26db0c…` Valid）和 dartraiden（37,177,760 B / `520de39b…`）都不同 → 来源待查（记录在冲突清单）。**19:0x 已换回原签 `0d26db0c…`（37,177,912 B，Valid NVIDIA，drivers + DriverStore），备份 `G:\NVIDIA-Backup-20261223\{drivers,driverstore}-nvlddmkm.sys.riolin`；Riolin 版与原版 32 个 PE 节逐字节相同（仅重签，无代码补丁）；G: nvlai DriverStore 72/72 文件与 475.14 原包哈希一致。**

## T2（P1）— Win8.1：AMD Renoir Vega 7（1002:1636）驱动可行性

**当前矛盾**：交接文档说无驱动；实盘 G: 有 `c7372507.inf` 27.20.20911.1001（oem10）。先验证“装上是否真能用”。

**步骤**
1. 确认 Win8.1 当前设备绑定（注册表 class 0001）与设备状态/错误码。
2. 跑 3D/DXVA 测试、分辨率、外接；记录是 Basic Display 还是 AMD。
3. 搜 `win7-amd-apu-graphics`、Win-Raid 118827/34203 的 Win8.1 成功案例；确认 Fix4 是否曾用于 Win8.1（文档说不要直接认定）。
4. 若驱动不能初始化：尝试仅换 INF/复制组件（一次一变量），记录 BlueScreen 或 Code。

## T3（P1）— Win7 Discrete：内屏黑（外屏正常）

**已知**：Hybrid 双显卡可工作并可扩展；Discrete 内屏黑、外屏可亮；GTX1650 在 Discrete 负责内屏 eDP。

**步骤**
1. 在 Discrete 下用 GPU-Z/设备管理器确认 GTX1650 是否 Code 43 或正常。
2. 采集 Win7 的 nvlddmkm 日志、ntbtlog、setupapi。
3. 变量：CSM 开/关；驱动版本（475.14 等）；BIOS GPU 模式。
4. 搜其他 R7000 / Renoir+GTX1650 的 Win7 Discrete 案例；记录 eDP 输出初始化/ GOP/VBIOS 行为。
5. 禁止将 Hybrid 下内屏正常当成 Discrete eDP 正常。
6. **E-W7-DESK（12-23 18:05 已备好，待重启）**：假设 Discrete 无 iGPU 时 Section019（Optimus 节）不点内屏 → 已把 dartraiden 475.14 `nv_dispi` 桌面节（INF 加 `1F99.3A43→Section186` 四行）复制到 `H:\NVIDIA-475.14-desktop`（1.53 GB），H: SOFTWARE RunOnce 加 `NVIDIA475DesktopInstall = H:\NVIDIA-475.14-desktop\setup.exe -s -clean -noreboot`。
7. **残留线索**：H: 仍有 UefiSeven 时代 `u7gop.sys`/`u7kbd.sys`（Start=0 服务）+ `ntbtlog.txt` 里 u7gop 加载 19 次（12-22 16:58）→ 是否影响 Discrete eDP 待验证（暂不动）。

## T4（P2）— Win7：no-CSM 启动链（两个魔改 EFI）+ ACPI/存储复核

**已知（12-23 18:1x 核对）**：当前 Win7 走西数盘独立 ESP（I:）的 **魔改 EFI**：`bootmgfw.efi`/`bootx64.efi` = 811,520 B（字节相同，SHA-256 `f87ea036…`，11.1.7601.27515，**NotSigned**，PE security dir 0），.bak = Win11 原版；**用户确认：关 CSM 的启动就是这个魔改 EFI，不是 UefiSeven**（S:/I: 无 UefiSeven 文件/条目）。与 H: 自带 `Windows\Boot\EFI\bootmgfw.efi`（745,392 B，6.1.7600.16385，Valid）不同。文件与 BCD 枚举已归档 `boot/efi/win7-esp/`。

**步骤**
1. 计算并记录两个 EFI 文件与 .bak 的 SHA-256（见 `docs/bios-uefi-csm.md`）。
2. 确认来源：是否 Win7 原版 bootmgfw、是否修改过、与 UefiSeven/Quibble 的关系。（18:1x：已确认不是 UefiSeven/Quibble；与 H: 自带 bootmgfw 不同版/不同大小；确切补丁点仍待反汇编）
3. 记录 BIOS 设置：CSM、Secure Boot、Boot Mode、Hybrid/Discrete。
4. 设计回退：.bak 复制回即可恢复 Win11 启动链。
5. ACPI：保留 acpi.sys 24056 备份/恢复；0x7B：核对 NVMe 驱动与 CDD。

## T5（P1）— 外设：AX200 Wi-Fi / 蓝牙（Win7 + Win8.1）

**2026-12-24 20:1x 更正：以下为当前状态。**

**Win7 Wi-Fi（原配可用栈，勿替换）**：Canonkong 24.20.2.1（Netwtw10）+ KMDF-NDIS-WDI 1.31.19041.1151 套件（Wdf01000/WdfLdr/WppRecorder/SleepStudyHelper/ndis/WdiWiFi）。USN 证实这些文件是 12-22 10:48–49 写入、12-23 未改；ntbtlog 12-22 16:58 已加载 → 是 12-22 原配。原 WLAN 8002 / ReasonCode 163851（0x2800B）；保留 `WirelessMode=63`、`ChannelMaskBand52/52J=0xFFFFFFFF`（双 ControlSet）。**不要换 WinSxS 的微软 1.11/1.9（会断 Wi-Fi）**。
**Win7 蓝牙（未解决，停止）**：12-23 的 `LowerFilters=ibtusb`/证书链/驱动副本是盲试，12-24 20:1x 已全回退。Intel 官方 Win7 最高 21.40.5 不含 8087:0029 → 无成熟公开方案，不再改；设备保持通用 BTHUSB。

**Win8.1 网卡（12-24 19:54 已回滚到历史 WDI-win8，待重启）**：12-23 15:32 的 KMDF 1.31 套件已证伪（12-24 17:45 启动 `\Windows\system32\drivers\Wdf01000.sys` 0xc0430007）。回滚：Wdf01000 1.15.10240.19624（886,552 / 2e9e9ed1…）、WdfLdr 1.13.9600.16384（60,224 / 6493f0c8…）、WppRecorder 6.3.9600.16384（23,392 / 3390dd32…），删 SleepStudyHelper；保留 ndis 10.0.9926.0、WdiWiFi 10.0.19041.488、Netwtw10 22.150.0.3，NdisImPlatform Start=4。归档 `G:\KMDF-1.31-Henan-Backup-20261224\`。历史 VHDX 方案只换 ndis/Wdf01000/WdiWiFi 三件。
**Win8.1 蓝牙**：不追（KMDF 1.15 已随 Wdf01000 1.15 回来，ibtusb 待验；不要再用 1.31）。

**步骤**
1. 先重启 Win8.1（Discrete+CSM关）确认回到桌面，看 `verify-win81.txt` 的 wdf 版本（应为 1.15/1.13/6.3）与 Wi-Fi。
2. Win7 重启看 `verify-win7.txt`（WirelessMode 63、无 LowerFilters）。
3. Win7 蓝牙不再尝试；若需可用外设，改用 USB 蓝牙 dongle 或 Intel 8265 等官方支持 Win7 的卡。

## T6：Win10 LTSB 2016（1607）— NVIDIA 556.12 回移植验证（新线）

**用户 2026-12-23 现象**：设备管理器显示正常，但“显示高级设置”仍是基本显示适配器，调不了亮度/分辨率，没有 NVIDIA 控制面板。


- 已有来源：Guru3D 556.12 回移植帖（1507–1709；GTX 900–RTX 40）。
- 已读文档：54 个 INF 修改、3 处 nvlddmkm.sys 补丁、test-signing 证书、Code 52 修复脚本。
- 任务：在 R7000 的 Win10 LTSB 2016 VHDX（`D:\2016ltsb.vhdx`）里确认：驱动安装成功、无 Code 52、显示输出与硬件加速、是否影响 CSM/Discrete。
- 注意：修改后的 nvlddmkm.sys 失去 NVIDIA 原签名，必须 testsigning 或禁用签名强制；Secure Boot 关闭。
- **12-23 进展**：13:39 启动（3085 已放宽签名）仍 Basic Display、NvAPI -6、无 219/3004/3033；静态导入闭包对 1607 ntoskrnl 10.0.14393.2273 / HAL 0 缺失（不导入 dxgkrnl.sys）→ 运行时兼容检查/显示初始化问题。`D:\2016ltsb.vhdx` 无 PowerShell → RunOnce 改 `cmd /c "C:\NVIDIA\verify-win10-gpu.cmd"`；`Services\nvlddmkm\ImagePath` 已改指 DriverStore 副本（备份 `J-SYSTEM-backup-20261223-before-imagepath.bin`）。
- **公开先例（Probable）**：MDL LTSB 2016 page 72（davevid468 / James Bond 007）556.12 在 1507/1607 LTSB 物理显示输出 + 硬件加速，均用 Legacy/CSM；canonkong 537.58 mod / 472.12+mod 成功；560.70+ 仅 headless。
- **Plan B**：537.58 DCH 仅改 INF（lightdev0/NVIDIA-DCH-Win10-v1607，GTX 970 + LTSB 2016 实测）或 canonkong 537.58 mod。

## 实验记录格式（统一）

| 字段 | 说明 |
|---|---|
| OS / build | 例如 Win8.1 6.3.9600.22221 |
| BIOS 模式 | Hybrid / Discrete |
| CSM | Enabled / Disabled |
| Boot | UEFI / Legacy |
| Disk | GPT / MBR |
| GPU driver | 版本 + 修改方式 |
| Internal display | 正常 / 黑屏 |
| HDMI | 正常 / 不识别 / 黑屏 |
| USB-C DP | 正常 / 不识别 / 黑屏 |
| Device Manager | 正常 / Code 43 / 其他 |
| Logs | 文件与错误码 |
