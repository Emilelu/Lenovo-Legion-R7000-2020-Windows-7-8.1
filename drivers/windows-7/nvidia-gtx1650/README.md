# Windows 7 — NVIDIA GTX 1650 Laptop (10DE:1F99 / SUBSYS 3A4317AA)

| 字段 | 内容 |
|---|---|
| 驱动名称 | NVIDIA 475.14 notebook（nvlai.inf） |
| 原始下载 | NVIDIA 475.14-notebook-win7-64bit-international（官方包） |
| 修改者 | 本项目的 INF 补丁（社区） |
| 原始版本 | 30.0.14.7514（2024-06-10） |
| 修改内容 | nvlai.inf 三个 NT 节加入 `%NVIDIA_DEV.1F99.3A43.17AA% = Section018/020/019, PCI\VEN_10DE&DEV_1F99&SUBSYS_3A4317AA` + [Strings] 名称行 |
| 支持的 Windows | Windows 7 SP1 x64 |
| 支持 PCI ID | 10DE:1F99 SUBSYS 3A4317AA（GTX 1650 Laptop） |
| 安装方式 | 系统内 setup.exe / 设备管理器；DISM 对 Win7 报 Error 30（0x8007001E） |
| 签名 | 修改 INF → 需要 testsigning |
| 需要 CSM | 安装时 CSM 开；装好后 Hybrid 可关 CSM 继续工作 |
| 真实硬件实测 | 是（R7000，交接文档 Confirmed） |
| 实测结果 | Hybrid：内屏正常+外屏可扩展；Discrete：内屏黑、外屏亮 |
| 已知问题 | Discrete 内屏黑；早期在 iGPU 驱动未就位时安装会黑屏（条件性）；实盘 `H:\Windows\System32\drivers\nvlddmkm.sys` = 37,177,912 B / `0d26db0c…` Valid NVIDIA（nvlai 原包）；**E-W7-DESK**（dartraiden nv_dispi 桌面节，1F99.3A43→Section186）已复制 `H:\NVIDIA-475.14-desktop`，RunOnce `NVIDIA475DesktopInstall` 自动装，待重启 |


