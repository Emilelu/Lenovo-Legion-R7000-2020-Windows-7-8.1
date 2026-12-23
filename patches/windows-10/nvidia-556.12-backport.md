# Win10 1507–1709 NVIDIA 556.12 回移植 — 补丁说明

来源：Guru3D 帖 <https://forums.guru3d.com/threads/nvidia-driver-556-12-backport-for-windows-10-1507%E2%80%931709-gtx-900-to-rtx-40-series.461579/>（dabvblov_153）。
基础包：556.12-desktop-win10-win11-64bit-international-dch-whql.exe（SHA-256 c067d3cc…）。

## INF（54 个 Display INF）
- `NTamd64.10.0...17134` → `NTamd64.10.0`（1 处/文件）
- 删 `.Software` 段 AddSoftware 两行（共 6818 行）
- DestinationDirs `nv_sysDrivers_RS_copyfiles*` 13→12（71 行）
- `%13%\nvlddmkm.sys` → `%12%\nvlddmkm.sys`（531 行）

## nvlddmkm.sys（3 处）
| 偏移 | 用途 |
|---|---|
| 0x39B412F | Code 37 bypass |
| 0xBDD417 | Code 43 / OS-root 兼容 |
| 0x101D9FA | 1507/1511 DdiBuildPagingBuffer 空指针 BSOD |

- 改后未签名 SHA-256：a7a7a575…06ab（60,689,544 B）
- test-signed SHA-256：d96802d7…36fd（60,672,944 B）
- 必须 testsigning / 关闭驱动签名强制；Code 52 修复需要 certutil 导入 Root + TrustedPublisher。

## 原帖安装后步骤
- 1507/1511：`HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\ImagePath` 指到 DriverStore 的 nvlddmkm.sys。
- NVIDIA Control Panel：DCH AppX 的 nvcplui.exe。

## 本机状态
- Win10 LTSB 2016（1607）在 `D:\2016ltsb.vhdx`。
- 用户 2026-12-23：设备管理器正常，但显示高级设置仍是基本显示适配器，无亮度/分辨率/NVIDIA 控制面板 → 未成功。
