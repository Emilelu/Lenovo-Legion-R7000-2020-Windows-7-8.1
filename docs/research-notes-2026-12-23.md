# 网络检索记录（2026-12-23）

> 以下为公开来源检索所得，不等于 R7000 实测；按证据等级标注。

| 主题 | 检索到的来源 | 结论 / 用途 |
|---|---|---|
| Win8.1 GTX 1650 / 1F99 Code 43 | 通用论坛、LTT、NVIDIA 论坛等；未找到 10DE:1F99 在 Win8.1 的公开成功实测 | 记为 **Unverified/无公开成功案例**；需本机取证（T1） |
| Win8.1 Vega 7 / 1002:1636 | Treexy 设备库列有 Renoir 通用条目（Win7–11），但非 R7000 实测；Win-Raid 讨论称 Fix4 面向 Win7，1636 需 CSM | 不能把 Fix4 当 Win8.1 方案；需实测（T2） |
| Win7 Discrete 内屏黑 | 未找到 R7000 2020 / Renoir+GTX1650 Win7 Discrete 的公开成功案例 | 只能本机排查（T3） |
| Win7 ACPI 0xA5 | Rireki/Win7_ACPI_Patch — https://github.com/Rireki/Win7_ACPI_Patch | 采用 acpi.sys 6.1.7601.24056（已确认） |
| NVIDIA 475.14 在 Win7/8.1 | Win-Raid 95479、AskWoody 讨论；Canonkong 475.14 内核补丁 | 对 GTX1650 无效，不重复推荐 |
| Win10 1507–1709 556.12 回移植 | Guru3D 461579（dabvblov_153） | 作为 Win10 LTSB 2016 的候选，待本机验证（T6） |
| AX200 Win7/8.1 | Win-Raid 35111、Wuyou 448278、Intel 000005602（官方只支持 Win10/11） | 只有第三方 WDI 回移植路线 |
| NVMe Win7 替代 | RDC nvmewin 3.6 — https://github.com/Retro-Driver-Consortium/rdc-nvmewin | 备用；当前 Win7 用 IaNVMe/stornvme 方案 |
| Win7/8.1 NVIDIA 签名 | dartraiden/NVIDIA-WIn7-Win8-Signed-Driver — https://github.com/dartraiden/NVIDIA-WIn7-Win8-Signed-Driver | 475.14 签名补丁包，作备选（未在 R7000 验证） |
| 纯 UEFI Win7 | UefiSeven-Next — https://github.com/hot-YUser/uefiseven-next | 历史尝试；已回滚，不在当前启动链（当前 Win7 CSM 关 = I: 魔改 bootmgfw，见 `boot/efi/win7-esp/`） |


## 17:30–17:50 第二轮网络检索（未解显示问题）

### Win10 LTSB 2016 — 556.12 有公开成功先例（重要）

- MyDigitalLife 帖 page 72: https://forums.mydigitallife.net/threads/discussion-windows-10-enterprise-n-ltsb-2016.73435/page-72
  - davevid468（2026-09）：556.12 预改包在 Windows 10 1507 LTSB 和 1607 LTSB 实测**物理显示输出 + 硬件加速**成功（RTX 3050，DP→VGA）。
  - James Bond 007：1607 LTSB（Zotac RTX 3050 / B550M K / Ryzen 5 4600G / DP→VGA）复现；并强调“I always run Windows in Legacy / CSM mode, never in UEFI mode”。
  - 同帖：560.70+ 在 1507–1607 只能 headless；1507–1607 有物理显示输出的最新版是 556.12；1703+ 用 610.74 也可以。
  - 同帖：canonkong 537.58 mod 在 1607 LTSB Test Mode 安装后可正常模式运行；472.12 标准版 + canonkong mod 在 1607 LTSB（GTX 1660 Ti）成功（MDL 87141 page 4）。
- 结论（Probable）：556.12 在 1607 本身可行；本机还差的变量最可能是 **UEFI vs Legacy/CSM**（成功者全用 CSM）。Plan B = 537.58 DCH 仅改 INF（lightdev0，已有记录）或 canonkong 537.58 mod。

### Win8.1 — INF 安装节：Win8.1=MSHybrid(Section018) vs Win7=Optimus(Section019)

- `G:\Windows\INF\oem2.inf` == `Win81-Drivers\01-GPU-NVIDIA-475.14\Extracted\Display.Driver\nvlai.inf`，sha256 e5ba9315…（475.14 3A43 patch）。其 `[NVIDIA_Devices.NTamd64.6.3]` → **Section018**；6.2→Section020；6.1→Section019。
- Section018（Win8.1 实装）: NvSupportMSHybrid=1; nv_miscBase_addreg__06 → EnableMsHybrid=1、EnableCoproc=2; CopyFiles nv_sysDrivers_copyfiles__02 只带 nvlddmkm.sys（无 nvpciflt.sys）; 无 NVSupportOptimus / 无 NVBusUpperFilter。
- Section019/020（Win7/8）: NVSupportOptimus=1、NVOptimusHCloneDisabled=1、NVBusUpperFilter=nvpciflt、CopyFiles nv_sysDrivers_copyfiles__01 含 nvpciflt.sys、AddService nvpciflt；nv_miscBase_addreg__03 无 EnableMsHybrid。
- 实盘对照：Win7 H: class0002 InfSection=Section019 + Services\nvpciflt(Start0) + Enum\PCI\1022:1633\...\UpperFilters=nvpciflt + Class{4532C9EB...}=nvpciflt + SOFTWARE\...\Global\CoProcManager；Win8.1 G: class0000 InfSection=Section018、EnableMsHybrid=1，无 nvpciflt 服务/文件（仅 DriverStore 有）/UpperFilters。
- 假设（Probable）：Win8.1 走 MSHybrid 节，本机 iGPU 是 Win7 改版驱动（非 WDDM1.3 合格）→ Hybrid 下外接不枚举；Discrete 无 iGPU 时 EnableMsHybrid=1 初始化失败 → Code 43。
- 已落盘 E-W81-OPT（见 windows-8.1-installation.md 17:5x）：按 Win7 的 Section019 安装态补齐 G:；18:02 用户明确目标配置 = Discrete + CSM 关，待按该配置重启验证。
- 其它未试候选：NVIDIA 430.39 是 2019-04 首个宣布支持 GTX 1650 notebook 的 Win7/8.1 驱动（NVIDIA 驱动页 146341）；472.12 标准版是 1607 上被点名可用的 r472 最后版本。

### 其余
- Win7 Discrete 内屏黑：仍未找到公开成功案例，只能本机取证（T3）。


### 18:0x — 430.39 候选已下载核对：不含 1F99（不能直接当方案）

- 已下载官方包（D:\Files\Workspace\LegacyOS\R7000-Legacy-Windows\Downloads\Drivers\430.39-desktop-win8-win7-64bit-international-whql.exe，517,156,320 B）与 430.39-notebook 同名包：**两个文件 SHA-256 完全相同**（NVIDIA 同包）。
- 解出的 nvlai.inf（70,767 B）/ nv_dispi.inf（424,835 B）中 **无 1F99、无 1650 字样**；只有 NVIDIA_DEV.1F82 = "NVIDIA GeForce GTX 1650"（桌面版）。→ 虽然驱动页文案写「GTX 1650 notebook」，该包不含我们 10DE:1F99 的 hardware ID。**不登记为方案**（要试仍需自行 patch 3A43，与 475.14 同路）。

## 2026-12-23 18:05 — Win7 下一实验 E-W7-DESK：换 nv_dispi 桌面节（已备好，等重启）

- 背景：Win7 已装的 475.14 **nvlai** 走 Section019（Optimus 节，NVSupportOptimus=1/nvpciflt）→ Hybrid 正常，Discrete 内屏黑外屏亮。
- 假设：Discrete（无 iGPU）下 Optimus 节不点内屏。改试 **nv_dispi 桌面节**（无 Optimus 标记，Section186 = 1F0A 桌面 GTX 1650 同款节）→ 也许能把 dGPU 当普通桌面显卡驱动内屏。
- 已做：dartraiden 475.14（已加 1F99.3A43 四行→Section186）包复制到 `H:\NVIDIA-475.14-desktop`（1.53 GB）；H: SOFTWARE RunOnce 加 `NVIDIA475DesktopInstall = H:\NVIDIA-475.14-desktop\setup.exe -s -clean -noreboot`（下一次登录自动装）。
- 注意：Win7 自带 dism 之前无法用（0xc150003a）；走 setup.exe 同 report 40 的 nvlai 安装办法。
- 若 setup 不生效或不安装：下次启动后看 `C:\Windows\Temp\verify-win7.txt` 的 displayclass/Devices。


### 19:2x — 537.58 DCH 官方包实测解包（Plan B）

- GitHub `lightdev0/NVIDIA-DCH-Win10-v1607` README（19:1x 读）：做法 = testsigning on → 用 7-Zip 解官方包 → 用补丁文件替换 → 跑 setup.exe → 提示发布者未知时选“仍安装” → 装完关 testsigning；作者在 GTX 970 + Win10 Enterprise LTSB 2016 实测，称最后可用版本 537.58（2023-10-10）。
- 本机解包 537.58 DCH（675,738,080 B / `d6345abe…dcb93`）：`nvltig.inf` 的 1F99.3A43 只在 `...17098` 节 → 1607（14393）不能直接匹配；详见 `patches/windows-10/nvidia-537.58-dch-plan-b.md`。
