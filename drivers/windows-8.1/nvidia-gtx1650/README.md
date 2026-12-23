# Windows 8.1 — NVIDIA GTX 1650 Laptop (10DE:1F99)

| 字段 | 内容 |
|---|---|
| 驱动名称 | NVIDIA 475.14（当前实盘：nvlai.inf 30.0.14.7514；历史曾用 nv_dispi.inf 改法） |
| 原始下载 | NVIDIA 475.14 官方包 |
| 修改者 | 社区 INF 补丁（本项目） |
| 原始版本 | 30.0.14.7514 |
| 修改内容 | 添加 `PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA` 设备行（nvlai 6.3 → Section018 MSHybrid）。**实盘 nvlddmkm.sys 并非原包**：G: 为 37,172,648 B / `b4fa31c2…` / UnknownError / CN=Riolin Limited；原包展开为 37,177,912 B / `0d26db0c…` Valid NVIDIA |
| 支持的 Windows | Windows 8.1 x64（非官方支持） |
| 支持 PCI ID | 10DE:1F99 SUBSYS 3A4317AA |
| 安装方式 | DISM 注入 / 系统内安装 |
| 签名 | testsigning（改 INF） |
| 需要 CSM | Discrete 需 CSM 开才能进外屏桌面 |
| 真实硬件实测 | 是（Code 43） |
| 实测结果 | Discrete + CSM 开：外屏桌面、内屏黑、Code 43；Hybrid：设备正常但 HDMI/DP 不枚举。E-W81-OPT（按 Win7 Section019 安装态补 nvpciflt 服务/桥 UpperFilters/class、删 EnableMsHybrid）已落盘，待重启验证 |
| 已知问题 | Code 43 未解决；Canonkong 475.14 内核补丁无效；不要重复；当前 nvlddmkm.sys 来源（Riolin 重签）待确认 |


