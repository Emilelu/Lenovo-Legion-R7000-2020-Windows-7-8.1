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
- 状态：**Unverified（仅解包核对，未改 INF、未安装）**。当前 VHDX 仍是 556.12 回移植。
