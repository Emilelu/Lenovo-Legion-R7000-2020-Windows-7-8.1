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
