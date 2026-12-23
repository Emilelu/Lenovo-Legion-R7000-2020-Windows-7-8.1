# Windows 8.1 — AMD Radeon Vega 7 (Renoir, 1002:1636)

| 字段 | 内容 |
|---|---|
| 驱动名称 | c7372507.inf 27.20.20911.1001（来自 Win7 Fix4 包） |
| 原始下载 | 同上 Win7 Fix4 |
| 修改者 | 社区 / 本项目 INF 补丁 |
| 原始版本 | 27.20.20911.1001 |
| 修改内容 | 同上 |
| 支持的 Windows | 官方为 Win7；Win8.1 未验证 |
| 支持 PCI ID | 1002:1636 |
| 安装方式 | DISM /Add-Driver /ForceUnsigned |
| 签名 | 需要 testsigning |
| 需要 CSM | 是（1636 已知需要） |
| 真实硬件实测 | 冲突：交接文档说未装/无驱动；实盘 G: 有 c7372507（oem10），显示类 0001 绑定 AMD Radeon Graphics |
| 实测结果 | Unverified — 需实测显示/加速 |
| 已知问题 | Fix4 不保证 Win8.1；不要把 Canonkong B25 当 Renoir |


