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
| 纯 UEFI Win7 | UefiSeven-Next — https://github.com/hot-YUser/uefiseven-next | 作为 no-CSM 备选；CSM 开时不兼容（历史） |
