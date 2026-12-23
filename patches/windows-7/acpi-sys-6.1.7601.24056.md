# Win7 acpi.sys 6.1.7601.24056（Rireki/Win7_ACPI_Patch）

- 来源：<https://github.com/Rireki/Win7_ACPI_Patch>
- 文件：`acpi.sys` 6.1.7601.24056，331,840 B。
- 位置：`C:\Windows\System32\drivers\acpi.sys`（先备份原版 `acpi.sys.orig`）。
- 作用：绕过 Win7 在 Renoir/EUCN41WW 上的 0xA5 ACPI_BIOS_ERROR。
- 状态：Confirmed（Win7 已过 0xA5）。
- 与 0x7B（NVMe）无关，见 `docs/nvme-storage.md`。
