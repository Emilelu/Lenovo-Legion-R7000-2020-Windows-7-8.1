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
- 注意：Win8.1 不要照搬 nvlai 版本（当前实盘是 nvlai，但文档记载 nv_dispi 版本；见冲突清单）。
