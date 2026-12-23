# ACPI 兼容性（0xA5）

## 现象（历史）

STOP 0x000000A5 `(0x11, 0x8, 0xFFFFFA800D038D88, 0x20160527)` — ACPI_BIOS_ERROR。EUCN41WW + Discrete + CSM 开时出现；CSM 关时卡住。

## 解决（Confirmed）

- 使用 Rireki/Win7_ACPI_Patch 的修改版 acpi.sys，版本 **6.1.7601.24056**，331,840 B。
- 放到 `C:\Windows\System32\drivers\acpi.sys`（备份原版为 `acpi.sys.orig`）。
- 效果：0xA5 消失，Win7 可以继续启动到下一阶段（曾遇到 0x7B，见 nvme-storage.md）。

## 来源

- <https://github.com/Rireki/Win7_ACPI_Patch>

## 注意

- 0xA5 与 0x7B 是两个不同问题，不要混为一谈。
- 若升级系统/恢复旧 acpi.sys，0xA5 会回来。
