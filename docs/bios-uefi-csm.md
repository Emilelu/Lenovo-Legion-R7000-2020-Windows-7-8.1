# BIOS / UEFI / CSM / 启动链

## 已知 BIOS 项

- EUCN41WW。
- 显卡模式：Hybrid（混合） / Discrete（独显直连）。
- CSM（Legacy Support）开关。
- Secure Boot（当前方案需要关闭，UefiSeven 等未签名 EFI 才能加载）。

## 当前启动布局（2026-12-23 13:54 实盘）

### 海力士盘 ESP（S:）

`{bootmgr}` → `S:\EFI\Microsoft\Boot\bootmgfw.efi`（Win11 原版 2,855,368 B，SHA-256 `d8ee3eb9725b14981aeca1cb2e9e984d39d6e8c6f6cec7f8a6d1cd4b15f7b45b`）

BCD 条目：
- Windows 11 → C:
- Windows 8.1 → G:
- Windows 10 → `vhd=[D:]\2016ltsb.vhdx`
- 三个条目均 `testsigning Yes`。

### 西数盘 ESP（I:，262MB）— Windows 7 专用

- `I:\EFI\Microsoft\Boot\bootmgfw.efi` = **811,520 B**，版本 **11.1.7601.27515**（win7sp1_ldr_escrow.241212-0631），SHA-256 `f87ea036c2972154d00da56be4664979ceab4d54bae4f10cba5320641df92e90`。
- `I:\EFI\Microsoft\Boot\bootmgfw.efi.bak` = 2,855,368 B（Win11 原版，SHA-256 d8ee3eb9…）。
- `I:\EFI\Boot\bootx64.efi` = 同上 811,520 B 文件；`bootx64.efi.bak` = 2,855,368 B。
- 用户报告：替换这两个文件后 **关 CSM 也能启动 Win7**。
- 来源/修改内容尚未确认（不是 UefiSeven：没有 UefiSeven 文件，也不是 40960B 的 UefiSevenNext）。可能为 Win7 原版 bootmgfw 或轻改；待验证。

### BCD（I:）Win7 条目

`{71f0568a-fdaa-11f1-9ed3-9979b9f3bc97}`：device/osdevice partition=H:，path `\Windows\system32\winload.efi`，testsigning Yes，hypervisorlaunchtype Off，bootlog Yes。

## 回退方法

- Win7 的 EFI 回退：把 `I:\EFI\Microsoft\Boot\bootmgfw.efi.bak` 覆盖回 `bootmgfw.efi`，`bootx64.efi.bak` → `bootx64.efi`（恢复 Win11 原版 boot manager；Win7 可能就不能 no-CSM 启动）。
- Win7 BCD 备份见历史 `Reports\BcdBackups\`（项目工作区）。
- 不要在未备份的情况下修改 `S:` 的 `bootmgfw.efi`（会影响 Win11/8.1/10 的启动链）。

## 历史 no-CSM 尝试（背景）

- UefiSeven-Next：需要 bootmgfw 替换；CSM 开时会卡 Legion logo，CSM 关时可进但只有 u7gop 帧缓冲；CSM 关下 AMD iGPU 驱动不能显示（1636 需要 CSM）。
- UltraWinEFI Loader：4 GB 以上 framebuffer 的 INT10 失败。
- Quibble：bootapp 0xc000007b；仅支持真分区 NTFS（后来 Win7 在 H: 才可考虑）。
- 当前最终方案为上面的 Win7 bootmgfw 文件（来源待查）。
