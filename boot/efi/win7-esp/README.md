# Win7 ESP（I:）魔改 EFI 存档 — CSM 关启动链

用户确认（2026-12-23 18:1x）：**Win7 关 CSM 的启动 = Win7 ESP（I:）上这份魔改 bootmgfw.efi，不是 UefiSeven**（S:/I: 均无 UefiSeven 文件；I:/S: BCD 均无 UefiSeven 条目）。

## 文件

| 仓库文件 | 源路径 | 大小 | SHA-256 | VersionInfo | 签名 |
|---|---|---|---|---|---|
| bootmgfw.efi | I:\EFI\Microsoft\Boot\bootmgfw.efi | 811,520 B | f87ea036c2972154d00da56be4664979ceab4d54bae4f10cba5320641df92e90 | 11.1.7601.27515 (win7sp1_ldr_escrow.241212-0631)；Microsoft Corporation；Boot Manager；OriginalFilename=bootmgr.exe | Get-AuthenticodeSignature = **NotSigned**；PE security directory VA=0 / Size=0 |
| bootx64.efi | I:\EFI\Boot\bootx64.efi | 811,520 B | 同上（与 bootmgfw.efi 字节相同） | 同上 | 同上 |

- `.bak`（2,855,368 B，Win11 原版 boot manager，10.0.26100.30227，Valid，SHA-256 `d8ee3eb9725b14981aeca1cb2e9e984d39d6e8c6f6cec7f8a6d1cd4b15f7b45b`）**不在仓库里**，在 I: 盘同名 `.bak`。
- 不是 UefiSeven：UefiSevenNext.efi 是 40,960 B，与此 811,520 B 文件不同；两 ESP 都无 UefiSeven 文件/目录。
- 与 H: 自带 `H:\Windows\Boot\EFI\bootmgfw.efi` 不同：后者 745,392 B，6.1.7600.16385（win7_rtm.090713-1255），签名 Valid，SHA-256 `0b04ccd7d518d8bb81429f4468781bd53edd3a0d4a269a4759f6138004c5d626`。
- 确切“魔改”点/来源：**Unverified**（未反汇编；仅知 811,520 B / 11.1.7601.27515 / NotSigned）。

## 启动链

- **CSM 关**：固件启动项 `Windows Boot Manager`（partition=I:，path \EFI\Microsoft\Boot\bootmgfw.efi，NVRAM 应用 id {3cff417e-fe29-11f1-afb2-806e6f6e6963}）→ `I:\EFI\Microsoft\Boot\BCD` → Windows 7 `{71f0568a-fdaa-11f1-9ed3-9979b9f3bc97}`（device/osdevice=H:，testsigning Yes，hypervisorlaunchtype Off，bootlog Yes）。
- **CSM 开**：S:（海力士 ESP）的 Win11 bootmgfw → 菜单 `Windows 7 (CSM)` `{8e7b69ec-637b-43fe-aebb-ecc41bd5536e}` → H:。
- 枚举快照：`BCD-I-enum.txt`（I:\EFI\Microsoft\Boot\BCD）、`BCD-S-enum.txt`（S:\EFI\Microsoft\Boot\BCD），2026-12-23 18:09 采集。

## 回退

把 I: 盘的 `.bak` 覆盖回 `bootmgfw.efi` / `bootx64.efi`（恢复 Win11 原版 boot manager；Win7 可能就不能 no-CSM 启动）。

## 备注

- 二进制是 Microsoft 的 Win7 Boot Manager（魔改/未签名版），按用户要求存档以便本机恢复与复现；版权归 Microsoft。
- H: 仍残留 UefiSeven 时代的 `u7gop.sys`/`u7kbd.sys` 与 Start=0 服务（见 docs/bios-uefi-csm.md）。
