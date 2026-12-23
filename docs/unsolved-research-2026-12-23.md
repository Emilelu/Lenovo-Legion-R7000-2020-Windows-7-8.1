# 未解显示问题调研与方案（2026-12-23 17:50）

| 问题 | 本轮新发现 | 已执行 | 待验证 |
|---|---|---|---|
| Win8.1 GTX 1650：Discrete Code 43 / Hybrid 外接不枚举 | **安装节差异**：Win8.1 用 Section018（MSHybrid 节，EnableMsHybrid=1，无 nvpciflt），Win7 用 Section019（Optimus 节：NVSupportOptimus、nvciflt、无 EnableMsHybrid） | **E-W81-OPT 已落盘**：按 Win7 安装态补齐 nvpciflt 服务/桥 UpperFilters/class、删 EnableMsHybrid、InfSection→Section019 | 下次 Win8.1 启动（先 Hybrid）看外接；Discrete 看 Code 43 |
| Win7 Discrete 内屏黑 | 仍无公开成功案例 | — | 本机取证 |
| Win10 LTSB 2016 556.12 未接管 | **MDL 公开成功先例**：556.12 在 1507/1607 LTSB 有物理显示输出（davevid468、James Bond 007，RTX 3050）；成功者全用 Legacy/CSM，不用 UEFI；canonkong 537.58 mod 也可 | 16:4x 已改 ImagePath→DriverStore（待重启） | 重启 Win10 后看 verify-win10-gpu.txt；不行再查 UEFI vs CSM / 537.58 Plan B |

## 1) Win8.1 — 为什么这轮值得试（证据链）

- `G:\Windows\INF\oem2.inf` == 475.14 的 `nvlai.inf` 原包 + 3A43 行（sha256 e5ba9315d2fdda8d），`[NVIDIA_Devices.NTamd64.6.3]` 指向 **Section018**；6.2→Section020，6.1→Section019。
- Section018（Win8.1 实装）：`NvSupportMSHybrid=1`；`nv_miscBase_addreg__06` 写 `EnableMsHybrid=1` / `EnableCoproc=2`；`CopyFiles = nv_sysDrivers_copyfiles__02` 只有 nvlddmkm.sys（**无 nvpciflt.sys**）；无 `NVSupportOptimus`、无 `NVBusUpperFilter`。
- Section019（Win7 实装）：`NVSupportOptimus=1`、`NVOptimusHCloneDisabled=1`、`NVBusUpperFilter=nvpciflt`、`nv_sysDrivers_copyfiles__01` 含 nvpciflt.sys、`AddService=nvpciflt`、`nv_miscBase_addreg__03`（无 EnableMsHybrid）。
- 实盘：Win7 H: → class0002 `InfSection=Section019` + `Services\nvpciflt`(Start 0) + `Enum\PCI\VEN_1022&DEV_1633...\3&2411e6fe&2&09\UpperFilters=['nvpciflt']` + `Control\Class\{4532C9EB-...}` Class=nvpciflt + `SOFTWARE\NVIDIA Corporation\Global\CoProcManager`；Win8.1 G: → class0000 `InfSection=Section018`、`EnableMsHybrid=1`，无 nvpciflt 服务/文件（仅 DriverStore 有）/UpperFilters。
- 推论（**Probable**）：Win7 Hybrid 外接正常 vs Win8.1 Hybrid 外接不枚举的差异，与这两套安装态一一对应。Win8.1 被放进 MSHybrid 节（面向 WDDM1.3 MS Hybrid，要求合格 iGPU 驱动；本机 iGPU 是 Win7 改版驱动）→ 外接不亮；Discrete 无 iGPU 时 `EnableMsHybrid=1` 初始化失败 → Code 43。
- **已落盘 E-W81-OPT**（备份 `D:\Files\System\BIOS Rescue\G-SYSTEM-backup-20261223-before-optimus.bin`）：删 class0000 `EnableMsHybrid`；`InfSection` → Section019；建 `Services\nvpciflt`（Type1/Start0/Error0/ImagePath `system32\DRIVERS\nvpciflt.sys`）、`Class\{4532C9EB...}`（Class=nvpciflt）、1022:1633 桥（3&2411e6fe&0&09）`UpperFilters=nvpciflt`；`nvpciflt.sys` 42,536 B 复制到 `G:\Windows\System32\drivers\`。回滚：SYSTEM 备份覆盖 + 删该 sys。
- 备选未试：NVIDIA 430.39 —— 已核对（18:0x）：官方包不含 1F99（只有桌面 1F82），见下；472.12 标准版仍可作候选（未核）。

## 2) Win10 LTSB 2016 — 公开先例（来源 MyDigitalLife LTSB 2016 帖 page 72–73）

- davevid468（2026-09）：556.12 预改包在 **1507 LTSB 与 1607 LTSB** 实测 **物理显示输出 + 硬件加速**（RTX 3050，DP→VGA）。
- James Bond 007：1607 LTSB（Zotac 3050 / B550M K / Ryzen 5 4600G / DP→VGA）复现；原话 **“I always run Windows in Legacy / CSM mode, never in UEFI mode”**。
- 同帖：560.70+ 在 1507–1607 只能 headless；1507–1607 有物理显示输出的最新版是 556.12。canonkong 537.58 mod 可于 1607 LTSB Test Mode 安装后正常模式运行；472.12 标准版 + canonkong mod 在 1607 LTSB（GTX 1660 Ti）成功（MDL 87141 p4）。
- 对 R7000：556.12 本身可行；未对齐变量按优先级：① UEFI vs Legacy/CSM（成功者全 CSM；VHDX 只能 UEFI，需另行评估）② 16:4x ImagePath→DriverStore 已落盘待重启 ③ Plan B 537.58 DCH 仅改 INF（lightdev0，已有记录）/ canonkong 537.58 mod。

## 3) Win7 Discrete 内屏黑

- 第二轮检索仍无公开成功案例；只能本机按 T3 取证（Discrete 下 GPU 是否 Code 43、ntbtlog、setupapi、eDP/EDID）。


---

## 2026-12-23 18:02 用户明确要求（最高优先级，修正此前“先 Hybrid”的临时指引）

**最终目标 = 独显直连（Discrete）+ CSM 关（纯 UEFI）下，内屏 + 外屏 都亮；Win8.1 和 Win10 也一样。**
- 用户原话：「win7是hybrid 开csm 内屏走核显才能亮 外屏也能走独显亮 我的需求是独显直连 且不开csm两个屏都能亮 win8.1和win10也要能这样」
- 此前任何“先切 Hybrid / 或 Discrete+CSM 开”的指引只是临时定位手段，**不是验收标准**；已把 D:\ 四份指引改写为以该目标配置为准。
- 对 Win8.1 E-W81-OPT 的验证：直接按 Discrete + CSM 关 试；若黑屏：长按电源回 Win11。
- 对 Win7：CSM 关启动 = Win7 ESP（I:）上的魔改 bootmgfw.efi（固件启动项 {3cff417e…} → partition=I:；**不是 UefiSeven**）；看 Discrete 下双屏是否都亮、GTX 1650 是否正常。
- 对 Win10：VHDX 本来就是 UEFI 启动（CSM 无关）+ Discrete，本就在目标配置。


### 18:0x — 430.39 候选已下载核对：不含 1F99（不能直接当方案）

- 已下载官方包（D:\Files\Workspace\LegacyOS\R7000-Legacy-Windows\Downloads\Drivers\430.39-desktop-win8-win7-64bit-international-whql.exe，517,156,320 B）与 430.39-notebook 同名包：**两个文件 SHA-256 完全相同**（NVIDIA 同包）。
- 解出的 nvlai.inf（70,767 B）/ nv_dispi.inf（424,835 B）中 **无 1F99、无 1650 字样**；只有 NVIDIA_DEV.1F82 = "NVIDIA GeForce GTX 1650"（桌面版）。→ 虽然驱动页文案写「GTX 1650 notebook」，该包不含我们 10DE:1F99 的 hardware ID。**不登记为方案**（要试仍需自行 patch 3A43，与 475.14 同路）。
