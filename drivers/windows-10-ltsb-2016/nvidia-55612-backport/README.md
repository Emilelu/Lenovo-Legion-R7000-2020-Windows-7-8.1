# Windows 10 LTSB 2016 (1607) — NVIDIA 556.12 回移植

| 字段 | 内容 |
|---|---|
| 驱动名称 | NVIDIA 556.12 desktop DCH backport（Win10 1507–1709） |
| 原始下载 | https://forums.guru3d.com/threads/nvidia-driver-556-12-backport-for-windows-10-1507%E2%80%931709-gtx-900-to-rtx-40-series.461579/ |
| 基础包 | 556.12-desktop-win10-win11-64bit-international-dch-whql.exe（659,283,184 B，SHA-256 c067d3cc…） |
| 修改者 | dabvblov_153 / 用户会话整理（测试签名由用户会话完成） |
| 原始版本 | 556.12 |
| 修改内容 | 54 个 INF 改 NTamd64.10.0；删 AddSoftware 6818 行；DestinationDirs 13→12 71 行；%13%→%12% 531 行；nvlddmkm.sys 3 处字节补丁；测试签名 + Code52 修复 |
| 支持的 Windows | Windows 10 1507–1709（LTSB 2016=1607 在范围内） |
| 支持 PCI ID | GTX 900 / 10 / 16 / RTX 20 / 30 / 40 |
| 安装方式 | 替换原包文件后 setup；或按文档的 Code52 修复脚本 |
| 签名 | 修改后 sys 为自签 test-signed；需 testsigning / 关闭驱动强制签名 |
| 需要 CSM | 不适用（Win10 原生 UEFI） |
| 真实硬件实测 | 未在 R7000 验证（Unverified） |
| 实测结果 | 用户 2026-12-23：设备管理器显示正常，但显示高级设置仍是基本显示适配器、无亮度/分辨率/NVIDIA 控制面板 → 未成功。后续核对：13:39 启动 3085 表明签名强制已放宽，但 NvAPI -6 / Control\Video 仅 BasicDisplay → nvlddmkm 未完成显示初始化；导入闭包对 1607 0 缺失；ImagePath→DriverStore 已改待重启 |
| 已知问题 | VHDX 无 PowerShell（RunOnce 已改 cmd）；AMD iGPU 未枚举（Discrete）；MDL 先例 1607+556.12 需 Legacy/CSM；Plan B = 537.58 DCH 仅改 INF（lightdev0）或 canonkong 537.58 mod |




## Plan B — NVIDIA 537.58 DCH（19:2x 已下载/解包，未安装）

- 官方包 `537.58-desktop-win10-win11-64bit-international-dch-whql.exe`：675,738,080 B，SHA-256 `d6345abe…dcb93`；解包 `Downloads\Prepared\NVIDIA-537.58-DCH-full\`。
- `nvlddmkm.sys` 59,190,392 B / `19dbe8ed…eb5f2` / 31.0.15.3758 / Valid NVIDIA；`nv_disp.cat` Valid WHQL；`nvpciflt.sys` 54,816 B / `201a3b0e…026a` Valid。
- **`nvltig.inf` 分 `...14393` 与 `...17098` 两节；1F99.3A43 只在 `...17098` 节（Section317）→ 1607 不能直接匹配**，需改节或加行；详见 `patches/windows-10/nvidia-537.58-dch-plan-b.md`。

- **lightdev0 zip 不含 nvltig.inf**（缺 8 个 Display INF）→ 不能直接用于 GTX 1650 Laptop；已按同配方（17098→14393 + 清空 AddSoftware）自打 `nvltig.inf`（8,725,023 B / `d2dd7b9a…`，未安装）。

- 回退包已备在 VHDX：`C:\NVIDIA\537.58-1607\`（537.58 DCH 全量 + 自打 `nvltig.inf` `d2dd7b9a…`；原版备份 `nvltig.inf.orig`）；556.12 失败时运行该目录 `setup.exe`。
