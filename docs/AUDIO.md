# 音频：ALC287 + 双 AW88399

## 当前可用

测试机由 1401 安装的 `NMXAudio.kext` 提供基础音频：

| 设备 | 方向 | 状态 |
|---|---|---|
| Realtek (0x0287) `Analog 2.0+HP/2.0` | 输出 | ✅ 有声（内置扬声器） |
| Realtek (0x0287) `Internal Analog` | 输出 | ❌ 静音 |
| Realtek (0x0287) 输入设备 | 输入 | ⚠️ 存在，未完整实测 |
| NVIDIA HDMI/DP | 输出 | 无外接屏时无效 |

设备命名有误导：`Analog 2.0+HP/2.0` 才是测试机有声的出口，`Internal Analog` 不是。

## 为什么缺少低频

硬件拓扑与部分 Y9000P 参考机相同：

```text
ALC287 ── pin 0x17 (woofer) ─┐
      └── pin 0x14 (tweeter) ─┤ 都接 DAC02
                                │
                    ┌───────────▼──────────┐
                    │ AW88399 #0  0x34     │ → 低音单元
                    │ AW88399 #1  0x35     │
                    └──────────────────────┘
```

测试机的人声/提示音清晰，但 60 Hz 纯音只有底噪，说明低音功放未驱动。不是“完全没有声音”。

## 上游现状

截至本记录：

- 没有可直接用于 AMD + ALC287 + AW88399 的完整 macOS 实现。
- `Ersiter/Legion-ALC287-AW88399-macOS` 是 Intel 83F5 参考，包含 AW88399Driver、VoodooI2C dual-resource 补丁和 AppleALC 共享 DAC 分支。
- `acidanthera/AppleALC` 的相关 PR/layout 仍有 Intel 控制器守卫；不能因为 codec 相同就直接套用。
- 测试机没有 Xcode，无法自行编译改守卫；因此暂缓。

## 不要做什么

- 不要仅凭 `ALC287` 就判断功放/接线/固件相同。
- 不要把 Intel Y9000P 的整套 AppleALC/功放包直接复制到 AMD 机器。
- 不要同时叠 `NMXAudio`、`AppleALC`、`SimpleHDA`、`VoodooHDA`；先确认谁占用了 HDA/amp。
- 不要在未备份的情况下改 `VoodooI2C` 的 I2C 资源解析；触控板也走这条链路。

## 相关

- https://github.com/Ersiter/Legion-ALC287-AW88399-macOS
- https://github.com/acidanthera/AppleALC
- https://github.com/laobamac/SimpleHDA