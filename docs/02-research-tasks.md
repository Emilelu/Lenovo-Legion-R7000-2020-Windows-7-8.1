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

## T4（P2）— Win7：no-CSM 启动链（两个魔改 EFI）+ ACPI/存储复核

**已知**：当前 Win7 走西数盘独立 ESP（I:），bootmgfw.efi/bootx64.efi = 811,520 B（11.1.7601.27515），.bak = Win11 原版；用户称关 CSM 可启动。

**步骤**
1. 计算并记录两个 EFI 文件与 .bak 的 SHA-256（见 `docs/bios-uefi-csm.md`）。
2. 确认来源：是否 Win7 原版 bootmgfw、是否修改过、与 UefiSeven/Quibble 的关系。
3. 记录 BIOS 设置：CSM、Secure Boot、Boot Mode、Hybrid/Discrete。
4. 设计回退：.bak 复制回即可恢复 Win11 启动链。
5. ACPI：保留 acpi.sys 24056 备份/恢复；0x7B：核对 NVMe 驱动与 CDD。

## T5（P1）— 外设：AX200 Wi-Fi / 蓝牙（Win7 + Win8.1 当前网卡损坏）

**Win7 已知（历史会话）**：Canonkong 24.20.2.1（Netwtw10）+ KMDF-NDIS-WDI；WLAN 日志 8002 / ReasonCode 163851（0x2800B）。之后改了 WirelessMode=63、ChannelMaskBand52/52J=0xFFFFFFFF（待验证）。蓝牙：BTHUSB Event 17；已注入 Intel BT 22.120.0.3（ibtusb.inf，oem28），待验证。

**Win8.1 新问题**：用户 2026-12-23 报告“网卡驱动是坏的”。需先采集设备管理器错误码与 System 日志。

**步骤**
1. 先 Win8.1：确认是 Wi-Fi 还是有线（Realtek）坏；设备状态/Code；DriverStore 版本。
2. Win7 Wi-Fi：用正式 WLAN profile（`netsh wlan add profile`）而不是“不使用配置文件”；路由器 WPA2-PSK(AES) only。
3. Win7 蓝牙：确认 PnP 是否绑 ibtusb；若仍失败则 Win7 无 Intel 蓝牙方案。
4. 每次只改一个参数，记录。

## T6：Win10 LTSB 2016（1607）— NVIDIA 556.12 回移植验证（新线）

**用户 2026-12-23 现象**：设备管理器显示正常，但“显示高级设置”仍是基本显示适配器，调不了亮度/分辨率，没有 NVIDIA 控制面板。


- 已有来源：Guru3D 556.12 回移植帖（1507–1709；GTX 900–RTX 40）。
- 已读文档：54 个 INF 修改、3 处 nvlddmkm.sys 补丁、test-signing 证书、Code 52 修复脚本。
- 任务：在 R7000 的 Win10 LTSB 2016 VHDX（`D:\2016ltsb.vhdx`）里确认：驱动安装成功、无 Code 52、显示输出与硬件加速、是否影响 CSM/Discrete。
- 注意：修改后的 nvlddmkm.sys 失去 NVIDIA 原签名，必须 testsigning 或禁用签名强制；Secure Boot 关闭。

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
