# Win10 LTSB 2016 (1607) — Plan B：NVIDIA 537.58 DCH（已下载/解包核对，未安装）

来源：NVIDIA 官方 537.58 Game Ready DCH（2023-10-04）。
- 直链：https://us.download.nvidia.com/Windows/537.58/537.58-desktop-win10-win11-64bit-international-dch-whql.exe
- 本地：`D:\Files\Workspace\LegacyOS\R7000-Legacy-Windows\Downloads\Drivers\537.58-desktop-win10-win11-64bit-international-dch-whql.exe`
- 大小 675,738,080 B；SHA-256 `d6345abe590e151796abc424d6661508735ab86cff58fb644f23d270e89dcb93`
- 解包：`...\Downloads\Prepared\NVIDIA-537.58-DCH-full\`（Display.Driver：181 文件 / 54 .inf / 3 .sys / 0 .sy_）

## 文件
| 文件 | 大小 | SHA-256 | 版本 | 签名 |
|---|---|---|---|---|
| nvlddmkm.sys | 59,190,392 B | 19dbe8ed10da6052ebff22b70f51b710c8233abb237bd544163025b1313eb5f2 | 31.0.15.3758 | Valid CN=NVIDIA Corporation |
| nvpciflt.sys | 54,816 B | 201a3b0ede6a927a61dc48bedd66d3aeceb2c77719964e073d7a801abad6026a | 31.0.15.3758 | Valid CN=NVIDIA Corporation |
| nvltig.inf | 8,854,375 B | 426f9115a9148575b25b9292d9e7962d5c6d86ac91a2e3971db58a2140c9a3b3 | DriverVer 10/04/2023, 31.0.15.3758；CatalogFile = NV_DISP.CAT | — |
| nv_disp.cat | 3,590,900 B | 08ad09f3b13e78d40b674914178b51090eabf99df3fd1571c7dcbb367d8b430b | — | Valid CN=Microsoft Windows Hardware Compatibility Publisher |

## INF 结构（Confirmed 19:2x）
- `[Manufacturer]`：`%NVIDIA_A% = NVIDIA_Devices,NTamd64.10.0...14393,NTamd64.10.0...17098`
- `[NVIDIA_Devices.NTamd64.10.0...14393]`（第 229 行）：168 条 model 行 / 49 个 DEV ID；**不含 1F99**
- `[NVIDIA_Devices.NTamd64.10.0...17098]`（第 399 行）：749 条 model 行 / 132 个 DEV ID；含
  `%NVIDIA_DEV.1F99.3A43.17AA% = Section317, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA`（第 745 行）
- `[Strings]`：`NVIDIA_DEV.1F99.3A43.17AA = "NVIDIA GeForce GTX 1650"`
- `Section317`：`NvSupportMSHybrid = 1`、`FeatureScore = CF`；`.Services` = nvlddmkm + NVDisplay.ContainerLocalSystem
- DestinationDirs：`nv_sysDrivers_RS_copyfiles__01 = 13`（与 556.12 原包相同，仍指 DriverStore）

## 对 1607 的含义（Probable）
- 1607（build 14393）只匹配 `...14393` 节 → 官方 537.58 原样安装时 **1F99 不在安装段**；lightdev0 的“只改 build 段”思路在 537.58 不能直接照搬：需把 `...17098` 节改成 1607 可匹配（如改成 `NTamd64.10.0` 并同步 Manufacturer 行），或把 1F99.3A43 行加进 `...14393` 节指向可用 Section。
- 若要完整安装，可能还需参照 556.12 回移植处理 AddSoftware / DestinationDirs 13→12（未验证）。
- 状态：**Unverified（仅解包核对；自打 nvltig 补丁见下，未安装）**。当前 VHDX 仍是 556.12 回移植。


## lightdev0 Release zip 实测对比（19:3x，Confirmed）

- GitHub `lightdev0/NVIDIA-DCH-Win10-v1607` 有两个 Release：`537.58-v1607-1709`（v2，2026-09-25，"Patched DCH 537.58 for GeForce 700—1080 Series"，说明 "This patch only works with Pascal cards and older"；changelog：removed `SectionXXX.Software` on .inf files, allowing install on 1703-1709）和 `537.58`（v1，2025-12-17）。两版资产同名 `537.58-desktop-win10-win11-64bit-international-dch-whql.zip`。
- 下载 v2 zip：`Downloads\Prepared\lightdev0-537.58-v1607-1709.zip`，1,694,016 B，SHA-256 `3e94ee47084def607af9e7a035d25d33f2be141fbab6c286b5e4fe6b6c93ea7f`。
- zip 内容 47 个文件 = 46 个 `Display.Driver\*.inf` + `HDAudio\nvhda.inf`（无 sys/cat/dll，只替换 INF）。
- **缺 8 个 Display INF：`nvamig.inf`、`nvblig.inf`、`nvcvig.inf`、`nvdmig.inf`、`nvhmig.inf`、`nvltig.inf`、`nvmiig.inf`、`nvtfig.inf`** → **不含我们 GTX 1650 Laptop 的 `nvltig.inf`（1F99.3A43.17AA 只在该 INF）**；zip 里 `nvacig.inf` 的 1F99 是 Acer SUBSYS 1025，不适用。→ lightdev0 现成 zip **不能直接用于本机**（与"只支持 Pascal 及更老"一致）。
- 逐行 diff 验证（nv_dispig.inf / nvacig.inf）：补丁只做两件事——
  1. 全部 `NTamd64.10.0...17098` → `NTamd64.10.0...14393`（2 处/文件：Manufacturer 行 + 节头；两个同名 `...14393` 节并存，靠 INF 解析合并）；
  2. 清空所有 `AddSoftware = ...` 行（nv_dispig 354 行、nvacig 416 行）。
  `DestinationDirs ... = 13` 未改（nv_dispig 27 处、nvacig 25 处，与原包一致）。

## 自打 nvltig.inf（19:3x，本地已生成，未安装）

- 按同一配方（仅两处替换 + 清空 AddSoftware）生成 `Downloads\Prepared\NVIDIA-537.58-DCH-1607-1F99-patch\Display.Driver\nvltig.inf`：
  - `NTamd64.10.0...17098` → `NTamd64.10.0...14393` 共 2 处（Manufacturer 行 + `[NVIDIA_Devices.NTamd64.10.0...17098]` 节头）；
  - 清空 `AddSoftware = ...` 共 1,702 行；
  - 8,725,023 B，SHA-256 `d2dd7b9a2a71b6ed8601bf514610357fb149064883163c141fd181fd2f786045`（原 8,854,375 B / `426f9115…a3b3`）。
  - 验证：`NTamd64.10.0...14393` 3 处（Manufacturer 行里 2 次 + 1 个节头？实际统计见日志：14393 出 3 行）、`17098` 0、`AddSoftware` 0；`%NVIDIA_DEV.1F99.3A43.17AA% = Section317, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA` 现落在 `[NVIDIA_Devices.NTamd64.10.0...14393]` 节内。
- 用法（若 556.12 失败后尝试）：把该文件覆盖回 `NVIDIA-537.58-DCH-full\Display.Driver\nvltig.inf`（备份原文件）→ VHDX 内 testsigning=Yes 已开 → 跑 setup.exe；"无法验证发布者"时选"仍然安装"。**未验证**（lightdev0 说 NV 只对 Pascal 及更老验证过；我们的 Turing 1F99 属自行扩展）。

## 导入闭包核对（19:3x，VHDX 只读挂载，Confirmed）

- 537.58 DCH `nvlddmkm.sys`（59,190,392 B / `19dbe8ed…eb5f2`）PE 导入：`HAL.dll` 4（KeQueryPerformanceCounter/KeStallExecutionProcessor/HalSetBusDataByOffset/HalGetBusDataByOffset）、`ntoskrnl.exe` 315、`NETIO.SYS` 4（Nmr* 4 个）、`ksecdd.sys` 1（BCryptGenRandom）；**不导入 dxgkrnl.sys**。
- 对 VHDX 内 1607（14393）导出逐一解析：`ntoskrnl.exe` 2,738 个导出 / `HAL.dll` 90 / `NETIO.SYS` 504 / `ksecdd.sys` 104 → **0 缺失**。
- 对比：556.12 回移植版导入 ntoskrnl 325 个（少 10 个），同样 0 缺失、不导入 dxgkrnl。→ 537.58 的导入层同样不构成 1607 阻塞点（与 lightdev0「GTX 970 + LTSB 2016 可安装」的先例一致）。仍缺 Turing 1650 的真机验证（Unverified）。
