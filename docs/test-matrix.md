# 可复现测试矩阵

> 2026-12-23 18:02 用户目标：三套系统在 **Discrete + CSM 关** 下内屏 + 外屏都亮（Hybrid + CSM 开只是旧临时态）。

## 统一记录字段

| 字段 | 取值 |
|---|---|
| OS / build | Win7 6.1.7601.28116 / Win8.1 6.3.9600.22221 / Win10 1607 |
| BIOS 模式 | Hybrid / Discrete |
| CSM | Enabled / Disabled |
| Boot | UEFI / Legacy |
| Disk | GPT / MBR |
| GPU driver | 名称+版本+修改方式 |
| Internal display | 正常 / 黑屏 |
| HDMI | 正常 / 不识别 / 黑屏 |
| USB-C DP | 正常 / 不识别 / 黑屏 |
| Device Manager | 正常 / Code 43 / 其他 |
| Logs | 文件与错误码 |

## 单变量实验顺序

### Win8.1 NVIDIA
1. 基线：当前 Win8.1 状态（Discrete + CSM 开）→ 记录 Code43/设备状态/日志。
2. 只改 CSM（开→关，Discrete）→ 观察是否仍黑。
3. 只改 GPU 模式（Discrete→Hybrid）→ 观察 Code43/外接。
4. 只改驱动版本（保持其它变量）。
5. 若 Code43 仍存在 → 换方向查 WDDM/初始化/VBIOS（不是继续换 INF）。

### Win7 Discrete 内屏
1. Hybrid 基线（已知正常）。
2. 切 Discrete（CSM 开）→ 内屏黑/外屏亮 → 记录 dGPU 状态。
3. 同一 Discrete 下 CSM 关。
4. 驱动版本/设置一次一改。

### Win7 no-CSM
1. 当前 I: 魔改 EFI（811,520 B）→ 记录启动结果。
2. 回退 .bak → 记录 CSM 开时是否正常。
3. 确认 EFI 来源/修改。

### Win10 1607
1. 当前 VHDX：设备管理器 + 显示高级设置 + 亮度/分辨率。
2. 确认 AMD iGPU 驱动是否缺失；补装后再看 NVIDIA。
3. 556.12 回移植：testsigning/Code52/显示输出。

## 输出模板

```
日期：
OS：
BIOS模式：Hybrid/Discrete
CSM：
Boot：
Disk：
GPU驱动：
内屏：正常/黑屏
HDMI：
USB-C DP：
设备管理器：
日志/错误码：
结论（Confirmed/Probable/Unverified）：
```
