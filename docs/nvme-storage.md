# NVMe / 存储驱动（0x7B）

## 0x7B 历史

- STOP 0x0000007B `(0xFFFFF880009A97E8, 0xFFFFFFFFC0000034, 0, 0)`。
- 0xC0000034 = STATUS_OBJECT_NAME_NOT_FOUND（启动设备不可访问）。
- 历史根因（2026-12-21）：Win7 镜像的 `CriticalDeviceDatabase\PCI#CC_010802` 指向 Samsung `secnvme` + `secnvmeF` 过滤；WD Blue SN570 不匹配 → 0x7B。
- 修复：CDD 的 `Service` 改为 `stornvme`，删除 `LowerFilters`。另确认 `stornvme.sys`（6.1.7601.23403）存在、Start=0。

## 当前 Win7 H: 实际（2026-12-23）

- 存在多个 NVMe 驱动：IaNVMe / secnvme / stornvme；实际 NVMe 控制器设备绑定到 IaNVMe（oem15，`ianvme.inf`）。
- 这说明镜像中可能有多个候选驱动；以设备实际绑定为准。不要在未确认 CDD/设备绑定前判断。
- 修改前务必导出/备份 `SYSTEM` hive；CDD 路径：`HKLM\SYSTEM\ControlSet001\Control\CriticalDeviceDatabase\PCI#CC_010802`。

## 参考

- RDC NVMe 3.6: <https://github.com/Retro-Driver-Consortium/rdc-nvmewin>
- Microsoft KB2990941 (stornvme hotfix for Win7)
