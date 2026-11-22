# 内屏 240 Hz：采证与实验结论

状态：**60 Hz 稳定；240 Hz 实验性/已封存**。不建议把 240 Hz 作为日用前提。

## 现象

- Windows 下同一块 BOE NE160QDM-NZB 内屏可运行 2560×1600@240，由 RTX 5060 直连（Discrete）。
- macOS 下 NullMoth 驱动只给出 60 Hz；`CGDisplayCopyAllDisplayModes` 的模式全部是 60 Hz。
- macOS 侧读到的 EDID 是 384 字节；Windows 注册表里同一面板有完整的 512 字节 EDID。

## Windows EDID 对照（已脱敏）

Windows 完整 EDID：

- 512 字节
- 基础块 0–127 与 macOS 提供的前 128 字节一致
- CEA 扩展块 128–255 的前缀一致
- 第二扩展块 256–383：tag `0x70`，DisplayID 2.0，section size `0x79`
- macOS 提供的 384 字节 EDID 在同一位置是全零

Windows EDID 的基础块只有一个 2560×1600@60 的 DTD；240 时序在 DisplayID 的 Type 7 块中：

```text
pixel clock  1175.040 MHz
active       2560 x 1600
htotal       2720  (HFP 48, Hsync 32, HBP 80)
vtotal       1800  (VFP 3, Vsync 6, VBP 191)
refresh      240.000 Hz
preferred, non-interlaced
```

DisplayID 的动态范围块同时给出 60–240 Hz、1175.040 MHz、seamless 支持。

基础 EDID 的 range limits 写成 `minV=60, maxV=240, minH=maxH=177 kHz`；177 kHz 与 240 Hz 所需的约 432 kHz 不一致，不能据此推导 240。

## 可能的 macOS 原因

macOS/NVRM 只读取/保留了 384 字节，或把第二扩展块清零，导致 DisplayID 的 240 时序完全丢失。不是面板没有 240。

## 试过的 override（实验性）

测试机曾把 384 字节的伪造 EDID 放到：

```text
/Library/NullMoth/edid-override/<panel-name>.bin
```

并把 preferred timing 改成 240。

- 第一次冷启动：成功，实际约 234 fps，稳定数分钟。
- 第二次冷启动：掉到 640×480，模式列表只剩 2 条，面板身份/时序异常。

同样输入得到不同结果，说明当前驱动在 DSC/模式协商上缺乏确定性。为了避免“开不了机/必须拔电放电”，测试机已移除 override，240 被封存。

## 安全建议

如果你仍要试验：

1. 先备份当前可启动 EFI 和 60 Hz 工作状态。
2. 使用自己机器导出的 512 字节 EDID；不要直接使用别人的 EDID 二进制。
3. 只把 `DisplayID` 的 Type 7 时序作为依据，不要使用基础块矛盾的 177 kHz 行频。
4. 准备恢复手段：能进 Recovery/Windows 删除 override；准备好完整关机放电。
5. 不要在一次实验中同时改 NVIDIA 驱动、SIP、TSC 或 Wi-Fi。
6. 出现 640×480/黑屏时，优先检查 NVRAM 背光（见 `TROUBLESHOOTING.md`），不要盲目重装。

## 来源

- Windows EDID/DxDiag/EnumDisplaySettings 数据：本项目在测试机 Windows 侧只读采集；原始 DxDiag、MAC/IP/SSID 和 EDID override 二进制未公开。
- NullMoth 驱动与 eDP 高刷相关 issue：
  - https://github.com/nullmoth/nvidia-macos-driver/issues/429
  - https://github.com/nullmoth/nvidia-macos-driver/issues/549
- NullMoth 驱动仓库：https://github.com/nullmoth/nvidia-macos-driver
- 240 Hz DisplayID 解码参考：VESA DisplayID 2.0 规范；本项目使用 `edid-decode` 的公开解析规则核对。

Windows 侧采证脚本与结果不随仓库公开原始 DxDiag/日志，只保留上表的脱敏结论。