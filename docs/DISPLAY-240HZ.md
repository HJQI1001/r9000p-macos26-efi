# 内屏刷新率与 HiDPI

状态（2026-12-01）：

| 项 | 结果 |
|---|---|
| **2560×1600 @ 240 Hz** | ✅ **原生可用**，模式表直接列出，不需要 EDID override |
| 可用分辨率 | 89 个（BetterDisplay 平滑缩放生成，全部 1 倍） |
| **HiDPI** | ❌ **不可用**，三条路径均验证失败 |
| 亮度 | 驱动层有缺陷，改用硬件固定 + 软件 Gamma |

> 本文取代早期"240 Hz 封存（No-Go）"的结论。那个结论基于旧驱动版本；当前驱动已把时序范围放开，240 Hz 直接出现在模式表里。

## 一、240 Hz：从"封存"到"原生可用"

### 早期为什么被封存

旧版驱动只给出 60 Hz，`CGDisplayCopyAllDisplayModes` 的模式全部是 60 Hz。当时的尝试是把 384 字节伪造 EDID 放到：

```text
/Library/NullMoth/edid-override/<panel-name>.bin
```

并把 preferred timing 改成 240。结果不稳定：

- 第一次冷启动：成功，实际约 234 fps，稳定数分钟
- 第二次冷启动：掉到 640×480，模式列表只剩 2 条

同样输入得到不同结果，说明当时驱动在 DSC / 模式协商上缺乏确定性。为避免"开不了机、必须拔电放电"，override 被移除，240 Hz 被封存。

### 现在为什么可用

驱动更新后，模式表直接包含 240 Hz 模式（当前共 27 个模式，含 `2560x1600@240`），**不再需要 EDID override**。

带宽账仍然成立：

```
1175.04 MHz × 24 bpp = 28.2 Gbps
eDP HBR3 4 lane 有效带宽 = 25.92 Gbps
```

所以这条模式必然走 DSC——也就是驱动侧的 DSC 扫描输出**已经能工作**，这与早期 #429 记录的"commit 成功但面板黑"不同。

### 验证边界

- 系统报告与模式表显示 240 Hz，界面可切换、可保持
- **未做**独立物理刷新测量（高帧率相机或外部采集）
- 建议观察：连续冷启动数次是否稳定；切换回 60 Hz 再切回是否正常

### 遗留风险

DSC 相关的问题在上游仍未完全关闭（`bppX16` 硬编码、slice 数按宽度取 2/4、`dtToKapi()` 不向 NVKMS 传 DSC 字段）。当前能用，但如果出现花屏、闪黑、掉回 640×480，先切回 60 Hz，不要反复试。

**不要再用 EDID override**——现在不需要，而且 256 字节的 override 曾直接破坏启动。

## 二、HiDPI：三条路径全部失败

### 路径 1：EDID 覆盖写入 89 条缩放时序

把带缩放时序的 EDID 覆盖写入设备，系统**不采纳**——模式表没有新增任何 HiDPI 模式。

### 路径 2：虚拟屏 4096×2560 + 镜像

用 BetterDisplay 建虚拟屏再镜像到内屏。镜像会**强制同尺寸时序**，虚拟屏的缩放能力传不到物理屏。

### 路径 3：直接选 HiDPI 模式

选中后驱动设置失败，系统**自动跳回 LoDPI**。

### 根因：驱动只实现"时序 = 缓冲"的 1:1 路径

两个证据：

**① `IOFBScalerInfo` 几乎全零**

驱动没有声明缩放能力。macOS 的 HiDPI 依赖 framebuffer 提供 scaler 信息，全零意味着系统认为这块屏"不支持缩放"。

**② 内建屏 109 个模式的缓冲全部等于逻辑尺寸**

正常支持 HiDPI 的机器上，一个 1280×800 逻辑分辨率会对应 2560×1600 的缓冲（2 倍）。这台机器上所有模式的 buffer 都等于逻辑尺寸——也就是驱动只实现了"时序 = 缓冲"，没有实现"缓冲放大后缩放扫描"。

**结论**：HiDPI 不是配置问题，是驱动功能缺失。改 config、换 SMBIOS、装 BetterDisplay 都绕不过去，只能等驱动实现 scaler，或者改驱动源码。

### 当前可用的替代

- 89 个 1 倍分辨率（BetterDisplay 平滑缩放生成），可按需选一个折中尺寸
- 如果只是嫌字小，优先调低分辨率而不是追 HiDPI

## 三、亮度：与显示栈相关的独立缺陷

系统亮度读数 65535/65535（100%），gamma 线性、无压暗。BetterDisplay 已设 `allowHardwareBrightness=0`（纯软件调光）。

驱动层的三个缺陷（详见 `docs/AUDIO.md` 之外的亮度分析）：

| 现象 | 机制 |
|---|---|
| 拖滑块一亮一暗 | `NVRMBacklightHandler::applyFire` 用单槽信箱取目标值，新值覆盖未处理值；无串行化；读回恒 0 |
| 满值按"加"跳最暗 | `doIntegerSet` 对 `0xFFFF` 边界无钳制，映射 5%–100% |
| 重启不记忆 | `DisableVariableWrite=true` + `WriteFlash=false`，驱动写的变量不落盘 |

16 位面板的亮度拆成 `0x722`(MSB) / `0x723`(LSB) **两次独立的 1 字节 AUX 写**，不是一次 2 字节事务——这是"闪"的根源。

**当前做法**：硬件固定在 80%，日常用 Gamma 脚本或 BetterDisplay 软件调光。

## 四、给使用者的建议

```
1. 先确认 60 Hz 冷启动稳定
2. 再切 240 Hz，观察是否稳定保持
3. 不要碰 EDID override（既不需要，也有破坏启动的历史）
4. HiDPI 不用试，等驱动
5. 亮度用硬件 + 软件组合，不要频繁拖滑块
```

## 来源

- NullMoth 驱动：https://github.com/nullmoth/nvidia-macos-driver
- eDP 高刷相关 issue：#429、#549
- NVIDIA NVKMS KAPI（620.70.06）：https://github.com/NVIDIA/open-gpu-kernel-modules/blob/620.70.06/src/nvidia-modeset/kapi/interface/nvkms-kapi.h
- DisplayID 2.0 解析：https://github.com/NVIDIA/open-gpu-kernel-modules/blob/620.70.06/src/common/modeset/timing/nvt_displayid20.c
- EDID 工具：https://github.com/nullmoth/nvidia-macos-driver/blob/main/tools/nvfb-edid.py

Windows 侧 EDID / DxDiag 原始数据不随仓库公开，只保留脱敏结论。
