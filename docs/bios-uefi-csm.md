# BIOS / UEFI / CSM / 启动链

## 已知 BIOS 项

- EUCN41WW。
- 显卡模式：Hybrid（混合） / Discrete（独显直连）。
- CSM（Legacy Support）开关。
- Secure Boot（当前方案需要关闭：I: 的 Win7 bootmgfw 未签名；testsigning 也需关闭驱动强制签名）。

## 当前启动布局（2026-12-23 13:54 实盘；18:1x 补充 Win7 no-CSM 核对）

### 海力士盘 ESP（S:）

`{bootmgr}` → `S:\EFI\Microsoft\Boot\bootmgfw.efi`（Win11 原版 2,855,368 B，SHA-256 `d8ee3eb9725b14981aeca1cb2e9e984d39d6e8c6f6cec7f8a6d1cd4b15f7b45b`）

BCD 条目（displayorder）：Windows 11（C:）、Windows 10（`vhd=[D:]\2016ltsb.vhdx`）、Windows 8.1（G:）、`Windows 7 (CSM)`（`{8e7b69ec-637b-43fe-aebb-ecc41bd5536e}` → H:，CSM 开用）。
S: BCD 里没有 UefiSeven 条目（`bcdedit /store S:\EFI\Microsoft\Boot\BCD /enum all` 搜不到）；`S:\EFI` 下也没有 UefiSeven 目录。

### 西数盘 ESP（I:，262MB）— Windows 7 专用（CSM 关启动链）

- `I:\EFI\Microsoft\Boot\bootmgfw.efi` = **811,520 B**，版本 **11.1.7601.27515**（win7sp1_ldr_escrow.241212-0631），SHA-256 `f87ea036c2972154d00da56be4664979ceab4d54bae4f10cba5320641df92e90`。`I:\EFI\Boot\bootx64.efi` 与它字节相同（同 SHA-256）。
- VersionInfo：Company=Microsoft Corporation，FileDescription=Boot Manager，OriginalFilename=bootmgr.exe；`Get-AuthenticodeSignature` = **NotSigned**；PE security directory VA=0 / Size=0。
- `I:\EFI\Microsoft\Boot\bootmgfw.efi.bak`、`I:\EFI\Boot\bootx64.efi.bak` = 2,855,368 B（Win11 原版 boot manager，10.0.26100.30227，签名 Valid，SHA-256 `d8ee3eb9…`）。
- **用户确认（2026-12-23 18:1x）：Win7 关 CSM 的启动就是 I: 这两个魔改 EFI，不是 UefiSeven。** S:/I: 无 UefiSeven 文件，BCD 里也无 UefiSeven 条目（UefiSevenNext.efi 为 40,960 B，与这两个 811,520 B 文件不是一回事）。
- 对照：`H:\Windows\Boot\EFI\bootmgfw.efi` = 745,392 B，6.1.7600.16385（win7_rtm.090713-1255），签名 Valid，SHA-256 `0b04ccd7d518d8bb81429f4468781bd53edd3a0d4a269a4759f6138004c5d626` → 与 I: 文件大小/版本都不同，不是同一文件。I: 文件的确切“魔改”点/来源仍 **Unverified**（未反汇编）。
- 已归档到仓库：`boot/efi/win7-esp/`（bootmgfw.efi、bootx64.efi、BCD-I-enum.txt、BCD-S-enum.txt、README.md）。
- 固件启动项：`{3cff417e-fe29-11f1-afb2-806e6f6e6963}` → partition=I:，path `\EFI\Microsoft\Boot\bootmgfw.efi`，description `Windows Boot Manager`（`bcdedit /enum firmware` 可见）。

### BCD（I:）Win7 条目

`{71f0568a-fdaa-11f1-9ed3-9979b9f3bc97}`：Windows 7，device/osdevice partition=H:，path `\Windows\system32\winload.efi`，testsigning Yes，hypervisorlaunchtype Off，bootlog Yes。
I: BCD 的 `{bootmgr}` 段 device 仍写 partition=S:，但固件项指向 I: 的 `bootmgfw.efi` 并加载 I:\EFI\Microsoft\Boot\BCD；其 displayorder 只有 {71f0568a…} 一项。
完整枚举：仓库 `boot/efi/win7-esp/BCD-I-enum.txt` / `BCD-S-enum.txt`。

### 历史 UefiSeven 残留（不在启动链）

- S:/I: 均已无 UefiSeven EFI 文件/目录（Confirmed 18:1x）。
- H: 仍留 UefiSeven 时代驱动文件：`H:\Windows\System32\drivers\u7gop.sys`（11,704 B，SHA-256 0c49127e…）、`u7kbd.sys`（12,216 B，SHA-256 6b68b7d5…，两者签名 Valid）；`H:\Windows\System32\config\SYSTEM` 仍有 `Services\u7gop`（Start=0, Group Video Init, ImagePath \SystemRoot\System32\drivers\u7gop.sys）与 `Services\u7kbd`（Start=0, Group Extended Base）（Confirmed 18:1x 读盘）。
- `H:\Windows\ntbtlog.txt`（UTF-16，最后写入 12-22 16:58）里 `u7gop`/`u7kbd` 各出现 19 次 `Loaded driver`，`nvlddmkm`/`nvpciflt` 15 次，`amdkmdag` 11 次 → 历史 no-CSM（UefiSeven）启动时 u7gop 确实加载过（Confirmed 18:2x 解码）。当前是否影响 Discrete 内屏 待验证，暂不动。

## 回退方法

- Win7 的 EFI 回退：把 `I:\EFI\Microsoft\Boot\bootmgfw.efi.bak` 覆盖回 `bootmgfw.efi`，`bootx64.efi.bak` → `bootx64.efi`（恢复 Win11 原版 boot manager；Win7 可能就不能 no-CSM 启动）。
- Win7 BCD 备份见历史 `Reports\BcdBackups\`（项目工作区）。
- 不要在未备份的情况下修改 `S:` 的 `bootmgfw.efi`（会影响 Win11/8.1/10 的启动链）。

## 历史 no-CSM 尝试（背景）

- UefiSeven-Next：需要 bootmgfw 替换；CSM 开时会卡 Legion logo，CSM 关时可进但只有 u7gop 帧缓冲；CSM 关下 AMD iGPU 驱动不能显示（1636 需要 CSM）。随后被回滚，当前不在启动链。
- UltraWinEFI Loader：4 GB 以上 framebuffer 的 INT10 失败。
- Quibble：bootapp 0xc000007b；仅支持真分区 NTFS（后来 Win7 在 H: 才可考虑）。
- 当前最终方案：I: 的 811,520 B Win7 bootmgfw（用户提供的魔改 EFI，来源/改点待查）。
