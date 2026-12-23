# Windows 7 — AMD Radeon Vega 7 (Renoir, 1002:1636)

| 字段 | 内容 |
|---|---|
| 驱动名称 | AMD Radeon-iCafe 21.11.1-Win7-64Bit-APU-Fix4 |
| 原始下载 | https://www.mediafire.com/file/9q001am469pupzl/AMD+Radeon-iCafe-21.11.1-Win7-64Bit-APU-Fix4.7z/file |
| 相关项目 | https://github.com/hrx114514x/win7-amd-apu-graphics |
| 修改者 | 社区（Win-Raid 34203 / iCafe Fix4） |
| 原始版本 | 27.20.20911.1001（C7372507.INF） |
| 修改内容 | INF 补 `PCI\VEN_1002&DEV_1636&SUBSYS_3A3F17AA&REV_C6` 克隆行（`W76A_INF_patched`） |
| 支持的 Windows | Windows 7 SP1 x64（不要直接认定 Win8.1 可用） |
| 支持 PCI ID | 1002:1636（Renoir，含本机 SUBSYS 3A3F17AA） |
| 安装方式 | DISM /Add-Driver /ForceUnsigned（Win7 镜像）或系统内安装 |
| 签名 | 非官方签名（需 testsigning/ForceUnsigned） |
| 需要 CSM | 是（1636 已知必须 CSM） |
| 真实硬件实测 | 是（R7000 4800H，用户确认完整硬件加速） |
| 实测结果 | Confirmed — Vega 7 完整硬件加速 |
| 已知问题 | Win8.1 未验证；Discrete 下不负责内屏 |


