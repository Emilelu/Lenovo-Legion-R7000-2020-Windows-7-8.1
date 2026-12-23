# Win7 NVIDIA 475.14 nvlai — 加入 10DE:1F99 / SUBSYS 3A4317AA

原版：NVIDIA 475.14 notebook 包，`Display.Driver/nvlai.inf`（30.0.14.7514）。
原版不包含本机 SUBSYS（1F99 只有其它 OEM 的 `SUBSYS_371F17AA`）。

在 `[NVIDIA_Devices.NTamd64.6.3]`（Section018）、`.6.2`（Section020）、`.6.1`（Section019）各加一行：

```
%NVIDIA_DEV.1F99.3A43.17AA% = Section018, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA
%NVIDIA_DEV.1F99.3A43.17AA% = Section020, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA
%NVIDIA_DEV.1F99.3A43.17AA% = Section019, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA
```

`[Strings]` 加：

```
NVIDIA_DEV.1F99.3A43.17AA = "NVIDIA GeForce GTX 1650"
```

- 状态：Confirmed（Win7 Hybrid 工作）。
- 安装：Win7 内 setup.exe / 设备管理器；DISM 对 Win7 报 Error 30（0x8007001E）。
- **Section 映射（Confirmed 12-23 解析 `G:\Windows\INF\oem2.inf`==`H:\Windows\INF\oem31.inf`，sha256 e5ba9315…，118,033 B）**：`NTamd64.6.3`（Win8.1）→ **Section018**：`NvSupportMSHybrid=1` + `nv_miscBase_addreg__06`（`EnableMsHybrid=1`、`EnableCoproc=2`），无 nvpciflt、无 NVSupportOptimus；`NTamd64.6.2` → Section020（Optimus 节）；`NTamd64.6.1`（Win7）→ **Section019**：`NVSupportOptimus=1`、`NVOptimusHCloneDisabled=1`、`NVBusUpperFilter=nvpciflt`、CopyFiles 含 `nvpciflt.sys`、AddService `nvpciflt`，无 `EnableMsHybrid`。
- **实盘差异**：Win7 实装 class0002 `InfSection=Section019` + `Services\nvpciflt`(Start 0) + 1022:1633 桥 `UpperFilters=nvpciflt` + `Class\{4532C9EB-FEF9-43AC-83DA-D5DE1F9A2BFF}`；Win8.1 实装 class0000 `InfSection=Section018` + `EnableMsHybrid=1`，无 nvpciflt 服务/桥过滤 → 这对应「Win7 Hybrid 外接正常 / Win8.1 Hybrid 外接不枚举」。E-W81-OPT 已按 Section019 安装态改 G:（见 docs/windows-8.1-installation.md）。
- 驱动文件（12-23 18:3x）：H: `nvlddmkm.sys` = 37,177,912 B / sha256 `0d26db0c…` / Valid NVIDIA（与原包一致）；`nvpciflt.sys` 42,536 B / `76f8a08d…` Valid。G: 18:3x 时为 Riolin 重签版（37,172,648 B / `b4fa31c2…` / UnknownError / CN=Riolin Limited），19:0x 已换回原签 `0d26db0c…`（备份 `G:\NVIDIA-Backup-20261223\*-nvlddmkm.sys.riolin`）。
