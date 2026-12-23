# Win8.1 NVIDIA 475.14 nv_dispi — 加入 10DE:1F99 / SUBSYS 3A4317AA

原版：NVIDIA 475.14 desktop 包，`Display.Driver/nv_dispi.inf`。该 INF 原本没有 1F99。
修改：在 `[NVIDIA_Devices.NTamd64.6.3]`、`.6.2`、`.6.1` 各加一行，指向 Section186（桌面 GTX 1650 1F0A 使用的节）：

```
%NVIDIA_DEV.1F99.3A43.17AA% = Section186, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA
```

`[Strings]` 加 `NVIDIA_DEV.1F99.3A43.17AA = "NVIDIA GeForce GTX 1650"`。

- 状态：**未解决**（Win8.1 仍 Code 43 / 外接不枚举；INF 匹配≠驱动工作）。
- 当前实盘（2026-12-23）G: 的 NVIDIA 包是 nvlai.inf 30.0.14.7514（oem2），不是 nv_dispi；两者都曾在历史中出现。
- 不要重复 Canonkong 475.14 内核补丁（已证实无效）。
