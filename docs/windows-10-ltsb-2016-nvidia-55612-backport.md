# Windows 10 LTSB 2016（1607）— NVIDIA 556.12 回移植

## 当前状态

- VHDX：`D:\2016ltsb.vhdx`（21.3 GB）；海力士 ESP BCD 条目 `{a8668c6a-fdf3-11f1-8253-002b672c3503}`，testsigning Yes。
- **用户 2026-12-23 最新反馈**：设备管理器显示正常，但“显示高级设置”仍显示 **基本显示适配器**，调不了亮度和分辨率，**没有 NVIDIA 控制面板**。
  - 说明：dGPU 驱动可能已装入，但系统显示栈仍由 Microsoft Basic Display 驱动；在 Hybrid 下内屏属 AMD iGPU（若 Win10 1607 缺 Renoir iGPU 驱动，就会显示基本适配器并无法调亮度/分辨率）；NVIDIA Control Panel 属 DCH AppX，回移植包可能未装。需按任务 T6 排查。

## 556.12 回移植摘要（来源：Guru3D 帖 + 用户提供文档）

- 原帖：<https://forums.guru3d.com/threads/nvidia-driver-556-12-backport-for-windows-10-1507%E2%80%931709-gtx-900-to-rtx-40-series.461579/>
- 作者：dabvblov_153（2026-08-28）。
- 基础包：`556.12-desktop-win10-win11-64bit-international-dch-whql.exe`（659,283,184 B，SHA-256 c067d3cc84bb0cc8b00050890d9924e1e4051c975844ad86f40728c8dfa5f4dd）。
- 支持范围：GTX 900 / 10 / 16 / RTX 20 / 30 / 40；Windows 10 1507–1709。
- INF 修改：54 个 Display INF 的 `NTamd64.10.0...17134` → `NTamd64.10.0`；删除 `.Software` 段 AddSoftware 行 6818 行；DestinationDirs 13→12（71 行）、`%13%\nvlddmkm.sys`→`%12%`（531 行）。
- `nvlddmkm.sys` 3 处字节补丁：
  - 0x39B412F Code 37 bypass
  - 0xBDD417 Code 43 / OS-root 兼容
  - 0x101D9FA 1507/1511 DdiBuildPagingBuffer 空指针 BSOD
- 测试签名：自签 Root CA + Code Signing 叶证书；修改后的 sys 重新签名（60,672,944 B，SHA-256 d96802d7…36fd）。
- Code 52 修复：certutil 导入 Root + TrustedPublisher，`bcdedit /set testsigning on`，替换未签名旧版 sys。
- 1507/1511 额外：`HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\ImagePath` 指到 DriverStore 的 nvlddmkm.sys。
- 原帖提示：改过的文件无 NVIDIA 原签名，必须关闭驱动强制签名。

## 在 R7000 上的状态：Unverified

尚未在该 VHDX 上完成显示输出/硬件加速验证；当前“基本显示适配器”现象需按以下顺序查：

1. 设备管理器里显示适配器有哪些？（NVIDIA? Microsoft Basic? AMD?）
2. 显示高级设置里“适配器”名称、驱动版本。
3. 是否装了 AMD iGPU 驱动（Win10 1607 的 Renoir 支持？）。
4. NVIDIA 556.12 是否真的绑定（设备状态/Code）。
5. 是否需要 NVIDIA Control Panel（DCH AppX 的 nvcplui.exe）。


## 实盘检查（2026-12-23 14:0x，VHDX 只读挂载）

- 包位置：`G:\NVIDIA_556.12_Backport_Win10_1507-1709`（含已 test-signed 的 nvlddmkm.sys d96802d7…36fd）；Code52 修复包：`G:\Code52-Fix`。
- Win10 VHDX 内：显示类 `{4d36e968...}\0000` = `oem40.inf` / NVIDIA GeForce GTX 1650 / **32.0.15.5612**（对应 `nvlti.inf_amd64_f19e518817d43ac1`）；`HardwareInformation.AdapterString` = **Microsoft Basic Display Adapter**，`HardwareInformation.MemorySize`=0，`Acceleration.Level`=0。
- `nvlddmkm.sys`（System32\drivers 与 DriverStore 的 nvlti 目录）都是 **60,672,944 B，SHA-256 d96802d7…36fd**（test-signed 版）。
- 证书：`NV556BackportTestRoot.cer`（thumbprint 4EA99C9A…）与 `NV556BackportTestSigner.cer`（556C450D…）已在 `SOFTWARE\Microsoft\SystemCertificates\Root` 与 `TrustedPublisher`。
- `nvlddmkm` 服务 ImagePath `\SystemRoot\system32\DRIVERS\nvlddmkm.sys`，Start=3。
- BCD（Windows 10 条目）`testsigning Yes`。
- **关键时间线**：最后一次启动 13:39:25；System 最后日志 13:46:03；`S:\EFI\Microsoft\Boot\BCD` 最后写入 **13:46:10** → 用户是在这次启动之后才开 testsigning（运行 Code52 修复）；所以 13:39 那次启动时测试签名尚未生效 → 下一次重启 Win10 才应生效。
- 设备枚举：无 `VEN_1002&DEV_1636`（未枚举 iGPU，疑似 BIOS 为 Discrete）；`10DE:1F99` 设备绑定 oem40，PnP 无 ProblemCode（Properties 中无 2）。
- 建议：重启 Win10 再看显示高级设置；若仍 Basic，则查 `nvlddmkm` 是否加载 / 事件日志。

## 2026-12-23 16:xx — 13:39 启动仍未接管显示的进一步证据

- 13:39:25 启动（不是 13:26 那次）是 13:38 NVIDIA setup.exe 安装 oem40/nvlti 后 setup.exe 发起的重启；13:38:36 setupapi 记录 `Query-removal during install ... vetoed ... Device required reboot (install) 0x17: CR_REMOVE_VETOED`，安装本身 exit(0)。
- **13:39:30 有 CodeIntegrity Event 3085**（「Code Integrity will disable WHQL driver enforcement for this boot session」）。与主机（testsigning=Yes）对照：主机每次启动都记 3085 → 13:39 启动时签名强制已放宽（testsigning 已生效），并非“13:46 写 BCD 之后才生效”。13:46:10 的 BCD 写入是 Code52 脚本再次执行 bcdedit 所致。
- 13:39 启动后既无 CodeIntegrity 3004/3033，也无 Kernel-PnP 219 nvlddmkm 失败，但：
  - `NvProfileUpdaterPlugin_1.log`（session container，13:39:35–13:44:35）：每分钟 `NvAPI_Initialize failed with -6`（主机 Win11 正常日志显示 `Driver version: 61088`）。
  - `Control\Video` 只有 `{2D4874C2-…}\Video` `Service=BasicDisplay`；主机有 NVIDIA 的 Control\Video 键（`HardwareInformation.AdapterString=NVIDIA GeForce GTX 1650`）。
  - `GraphicsDrivers\Configuration` 里内屏 SHP1574 的配置挂在 `MSNILSHP15740_…_1414_008D_…`（1414 = Microsoft Basic Display），NVIDIA 的 `MSNILNOEDID_10DE_1F99_…` 只有 NOEDID 配置。
  - 显示类键 0000 `HardwareInformation.AdapterString` 仍为 `Microsoft Basic Display Adapter`，`MemorySize=0`，lwt 停在 13:38:35（安装时）。
  - `Services\nvlddmkm` 下无 `Enum` 子键（主机 Win11 有 `Enum\0 = PCI\VEN_10DE&DEV_1F99...`；Win7 H: 与 Win8.1 G: 也没有，不能单独作证据）。
  - 设备实例 `PCI\VEN_10DE&DEV_1F99...\4&2de7d7fd&0&0009`：`ConfigFlags=0`、`Service=nvlddmkm`、`Driver={4d36e968...}\0000`，无 Problem。
  - 无 AMD iGPU（`VEN_1002` 从未出现在 setupapi/Enum\PCI）→ 该 VHDX 一直以 Discrete 模式启动。
- DriverStore 中只有 nvhda / nvlti / nvraid 三个 nv* 包；`nvpcf` 服务没有也不影响（主机 Win11 同样没有 nvpcf/nvpciflt 服务）。`nvlti` 目录 137 个文件，`nvldumdx.dll`、`nvwgf2umx.dll`、`nvoglv64.dll`、`nvapi64.dll`、`nvcuda.dll`(System32) 均在。
- 结论：13:39 那次启动里，驱动文件/签名/服务/设备绑定均已就绪，但 nvlddmkm 没有完成显示初始化（既无 PnP 失败事件，也未被 Basic Display 取代的日志）→ **下一次 Win10 启动需采集 `nvlddmkm` 是否被 PnP 调用**（见 troubleshooting）。

## 先例与备选（2026-12-23 补）

- GitHub `lightdev0/NVIDIA-DCH-Win10-v1607`：DCH 驱动**只改 INF**（去掉 build 限定）即可在 1607–1709 安装，作者在 GTX 970 + Windows 10 Enterprise LTSB 2016 实测通过；最后可用版本 537.58（2023-10-10）。说明 1607 原生支持 DCH 驱动模型，556.12 需要的 3 处内核补丁是 537.58 之后新增检查的产物。
- 该做法安装时可能提示「Windows can't verify the publisher…」→ 选「Install this driver software anyway」，或临时开 testsigning，装完关闭。
- **Plan B**：若 556.12 在 1607 上重启后仍不接管显示，改试 537.58 DCH（仅改 INF 的 build 段即可安装）；537.58 覆盖 GTX 16 系。

## 重启后自动验收（2026-12-23 16:4x）

- 已把 `scripts/verify-after-reboot/verify-win10-gpu.ps1` 复制到 `C:\NVIDIA\verify-win10-gpu.ps1`。
- 已在 `SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce` 追加 `NVIDIAVerify` = `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\NVIDIA\verify-win10-gpu.ps1"`（与当时已有的 `InstallNVCPL` 并列；17:0x 发现 VHDX 无 powershell.exe，已改为 cmd 版并删 InstallNVCPL，见下）→ 登录后自动生成 `C:\Users\<用户>\verify-win10-gpu.txt`。

## 2026-12-23 16:4x — ImagePath 改指 DriverStore（实验，下一次启动生效）

- 推理：556.12 的原始 INF 本来把 ServiceBinary 放在 `%13%`（DriverStore）——回移植为 1507/1511 SetupAPI 改成了 `%12%`（System32\drivers）；原帖也说明“从 DriverStore 位置加载后功能更完整”。1607 仍是 pre-1703 的 DCH 早期模型，硬件/固件旁路文件（DriverStore nvlti 目录 137 个文件）与 nvlddmkm 同目录，改回 DriverStore 路径可排除“驱动找不到同目录文件而静默中止”的可能。
- 已改（备份 `D:\Files\System\BIOS Rescue\J-SYSTEM-backup-20261223-before-imagepath.bin`）：
  `HKLM\SYSTEM\ControlSet001\Services\nvlddmkm\ImagePath` →
  `\SystemRoot\System32\DriverStore\FileRepository\nvlti.inf_amd64_f19e518817d43ac1\nvlddmkm.sys`（与 System32 副本同哈希 d96802d7…，主机 Win11 也是 DriverStore 路径）。
- 回滚：把 ImagePath 改回 `\SystemRoot\system32\DRIVERS\nvlddmkm.sys`。

## 2026-12-23 17:0x — VHDX 内无 PowerShell（powershell.exe 不存在）

- 确认 `J:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` 不存在（目录在、exe 不在）→ 之前的 RunOnce（`NVIDIAVerify=...ps1`、`InstallNVCPL=Add-AppxPackage`）不会生效。
- 已改为批处理验收：`C:\NVIDIA\verify-win10-gpu.cmd`（纯 cmd：wmic / reg / wevtutil / bcdedit / dir，输出 `%USERPROFILE%\verify-win10-gpu.txt`，GBK 文本）。
- RunOnce 已改：`NVIDIAVerify` = `cmd /c "C:\NVIDIA\verify-win10-gpu.cmd"`；`InstallNVCPL` 已删（无 PowerShell 装不了 AppX；NVCPL 走 `C:\NVIDIA\ControlPanel\nvcplui.exe` 快捷方式）。
- 注意：RunOnce 以普通用户令牌运行，`bcdedit` 段可能报权限错误（无害，其余照常）。


## 2026-12-23 18:3x — 静态导入闭包核对（VHDX 只读挂载，Confirmed）

- DriverStore `nvlti.inf_amd64_f19e518817d43ac1\nvlddmkm.sys` = 60,672,944 B，SHA-256 `d96802d7…36fd`（与文档一致，test-signed）。
- PE 导入表：`HAL.dll` 4、`ntoskrnl.exe` 325、`NETIO.SYS` 4、`ksecdd.sys` 1；对 1607 的 `ntoskrnl.exe` 10.0.14393.2273 / `HAL.dll` 导出逐一解析 → **0 缺失**。不导入 `dxgkrnl.sys`（1607 `dxgkrnl.sys` 37 个导出无 `DxgkInitialize`；`ntoskrnl.exe` 2741 个导出无 `Dxgk*`）。
- 结论：导入层不是阻塞点（文件/签名/服务/设备绑定/内核导入都解析成功），问题在运行时 OS 兼容检查或显示初始化路径（与 13:39 启动无 PnP 219、NvAPI -6、Control\Video 仅 BasicDisplay 一致）。
- `C:\NVIDIA\verify-win10-gpu.cmd` 与仓库 `scripts/verify-after-reboot/verify-win10-gpu.cmd` 哈希一致（2,929 B）。


## 2026-12-23 19:2x — Plan B：NVIDIA 537.58 DCH 官方包已下载并解包核对（未安装）

- 包：`537.58-desktop-win10-win11-64bit-international-dch-whql.exe`，675,738,080 B，SHA-256 `d6345abe590e151796abc424d6661508735ab86cff58fb644f23d270e89dcb93`；本地 `D:\Files\Workspace\LegacyOS\R7000-Legacy-Windows\Downloads\Drivers\`，解包在 `...\Downloads\Prepared\NVIDIA-537.58-DCH-full\`。
- 官方直链：https://us.download.nvidia.com/Windows/537.58/537.58-desktop-win10-win11-64bit-international-dch-whql.exe（同目录 `...-nsd-dch-whql.exe` 也存在，675,858,776 B，未下载）。官网已无 537.58 Standard 包（`...-whql.exe` 404）。
- `Display.Driver`：181 文件（54 个 `.inf`、3 个 `.sys`，无 `.sy_`）。
  - `nvlddmkm.sys` 59,190,392 B / SHA-256 `19dbe8ed10da6052ebff22b70f51b710c8233abb237bd544163025b1313eb5f2` / 31.0.15.3758 / **Valid CN=NVIDIA Corporation**。
  - `nvpciflt.sys` 54,816 B / `201a3b0ede6a927a61dc48bedd66d3aeceb2c77719964e073d7a801abad6026a` / 31.0.15.3758 / Valid NVIDIA。
  - `nv_disp.cat` 3,590,900 B / `08ad09f3b13e78d40b674914178b51090eabf99df3fd1571c7dcbb367d8b430b` / Valid WHQL（Microsoft Windows Hardware Compatibility Publisher）。
  - `nvltig.inf`（8,854,375 B / `426f9115a9148575b25b9292d9e7962d5c6d86ac91a2e3971db58a2140c9a3b3`）：DriverVer `10/04/2023, 31.0.15.3758`，CatalogFile `NV_DISP.CAT`。
- **关键结构（Confirmed）**：`[Manufacturer]` 为 `%NVIDIA_A% = NVIDIA_Devices,NTamd64.10.0...14393,NTamd64.10.0...17098`，两个节分开：
  - `[NVIDIA_Devices.NTamd64.10.0...14393]`（第 229 行）：168 条 model 行 / 49 个 DEV ID，**不含 1F99**。
  - `[NVIDIA_Devices.NTamd64.10.0...17098]`（第 399 行）：749 条 model 行 / 132 个 DEV ID，含 `%NVIDIA_DEV.1F99.3A43.17AA% = Section317, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA`（第 745 行）。
  - `[Strings]` 有 `NVIDIA_DEV.1F99.3A43.17AA = "NVIDIA GeForce GTX 1650"`。
  - `Section317`：`NvSupportMSHybrid = 1`、`FeatureScore = CF`；`.Services` 装 `nvlddmkm` + `NVDisplay.ContainerLocalSystem`。
  - DestinationDirs 仍是 `nv_sysDrivers_RS_copyfiles__01 = 13`（与 556.12 原包相同）。
- 对 1607（build 14393）的含义（**Probable**）：系统只匹配 `...14393` 节 → 原样安装 537.58 DCH 时 1F99 不在安装段；lightdev0 的“只改 build 段”方法在 537.58 上不能直接照搬（需把 `...17098` 节改成 1607 可匹配，或把 1F99.3A43 行加进 `...14393` 节）；安装可能还需参照 556.12 补丁处理 AddSoftware / Destination13→12（Unverified）。
- 详见 `patches/windows-10/nvidia-537.58-dch-plan-b.md`。当前 VHDX 未安装 537.58，仍是 556.12 回移植。


## 2026-12-23 19:3x — lightdev0 补丁 zip 对比与自打 nvltig.inf（Plan B 预备）

- lightdev0 Release `537.58-v1607-1709` 的 zip（1,694,016 B / `3e94ee47…`）只含 46 个 Display INF + nvhda.inf，**缺 nvltig.inf**（及 nvamig/nvblig/nvcvig/nvdmig/nvhmig/nvmiig/nvtfig）→ 现成补丁不含 GTX 1650 Laptop（1F99.3A43.17AA）的 INF，不能直接用。
- 其配方经 diff 确认只有两项：① `NTamd64.10.0...17098` → `NTamd64.10.0...14393`（2 处/文件：Manufacturer + 节头）；② 清空 AddSoftware 行。DestinationDirs 13 未改。
- 已同配方自打 `nvltig.inf`：`Downloads\Prepared\NVIDIA-537.58-DCH-1607-1F99-patch\Display.Driver\nvltig.inf`，8,725,023 B / `d2dd7b9a2a71b6ed8601bf514610357fb149064883163c141fd181fd2f786045`；`1F99.3A43.17AA → Section317` 现落在 `...14393` 节。未安装、未验证。
- 详见 `patches/windows-10/nvidia-537.58-dch-plan-b.md`。


## 2026-12-23 19:3x — 537.58 DCH 导入闭包核对（VHDX 只读挂载）

- 537.58 `nvlddmkm.sys`（59,190,392 B / `19dbe8ed…eb5f2`）导入 HAL.dll 4 / ntoskrnl.exe 315 / NETIO.SYS 4 / ksecdd.sys 1，不导入 dxgkrnl.sys；对 1607 导出（ntoskrnl 2,738 / HAL 90 / NETIO 504 / ksecdd 104）**0 缺失**。→ 导入层不阻塞；仍待真机验证。


## 2026-12-23 19:4x — 537.58 回退包已放进 VHDX（`C:\NVIDIA\537.58-1607\`）

- 把 `Downloads\Prepared\NVIDIA-537.58-DCH-full` 全量复制进 VHDX（1,415 文件 / 2,723,565,752 B），并把自打 `nvltig.inf`（`d2dd7b9a…`）换入 `Display.Driver\`，原文件保留为 `nvltig.inf.orig`（`426f9115…`）。
- 目录内附 `README-537.58-1607.txt`（说明：已打补丁、testsigning 已开、运行 setup.exe、出现"无法验证发布者"选仍安装）。
- 前置状态不变：当前仍以 556.12 回移植为待测主方案；若 556.12 重启后仍失败，可直接在 Win10 里运行 `C:\NVIDIA\537.58-1607\setup.exe`。
- VHDX 剩余空间 5.55 GB（总 21.34 GB）；已 detach。
