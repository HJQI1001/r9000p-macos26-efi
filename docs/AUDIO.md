# 音频：ALC287 + 双 AW88399

## 当前可用

测试机由 1401 安装的 `NMXAudio.kext` 提供基础音频；该 kext 不在公开 EFI 中，当前安装包的版本/来源尚未核实。

| 设备 | 方向 | 状态 |
|---|---|---|
| Realtek (0x0287) `Analog 2.0+HP/2.0` | 输出 | 有声（内置扬声器） |
| Realtek (0x0287) `Internal Analog` | 输出 | 静音 |
| Realtek (0x0287) 输入设备 | 输入 | 存在，未完整实测 |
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

测试机人声/提示音清晰，但 60 Hz 纯音只有底噪，说明低音功放未驱动。不是“完全没有声音”。

## 上游现状与门禁

- 没有可直接用于 AMD + ALC287 + AW88399 的完整 macOS 实现。
- `Ersiter/Legion-ALC287-AW88399-macOS` 是 Intel 83F5 参考，包含 AW88399Driver、VoodooI2C dual-resource 补丁和 AppleALC 共享 DAC 分支；不能直接移植到 AMD 83LV。
- AppleALC PR #975 仍为 open、未合并；layout 99 没有完成真机启动验证。
- NMXAudio 1.1.1 的 native 后端主要处理 codec pin/EAPD 和标准 HDA 路径，不等于 AW88399 的 ACF/DSP/校准/功放保护实现。
- 参考 ACF 为 152416 字节，SHA-256 `1e927c9bca76d868181c0f81df2bccef3cf19c7d0910219f229360c87babd42c`；公开 release 不含该固件，再分发许可未建立。只能考虑机主合法已有的本地副本。

### 83LV 的拓扑（已从 DSDT 核实）

```
\_SB.I2CB.SPKR
  _HID  = AWDZ8399
  _CRS  = 两个 I2cSerialBus（0x34 / 0x35）
I2C 控制器：AMDI0010（AMD DesignWare）
HDA 节点  ：\_SB.PCI0.GP18.AZAL      ← 不是 HDEF
```

这解释了为什么 83F5 的包不能直接装：它的 AppleALC guard 写死 `HDEF + 8086:7F50`（Intel），而 83LV 是 `AZAL + AMD HDA`。移植至少要做四件事：

1. AppleALC guard 改成 `AZAL` + AMD HDA 控制器（预计 `1022:15E3`，需 `ioreg` 确认）
2. 为 `17aa3927/3928` 建 layout，确认 pin17（低音）/ pin14（高音）都走 DAC02
3. `import_firmware.py` 的 83F5 哈希/长度换成 83LV 的 ACF
4. 停掉 NMXAudio——它不提供 `AppleHDAEngineOutput`，AW88399Driver 找不到播放引擎

因此 AW88399 当前判定 **NO-GO**。真正动手是一个小型移植项目，不是装个 kext。未来实验必须先证明 83LV 的 SPKR/I2C controller/resource 拓扑（上面已给出），使用锁定 fork 和从源码构建的驱动，完整移除 NMXAudio/旧 AuxKC/冲突 HDA kext，并准备 EFI、音频 kext、AuxKC、HAL 的整组回滚。不得复制 83F5 的 `PciRoot(0x2)`、UID 2 或 Intel guard。

## 现在可做的只读采集

```bash
kmutil showloaded --list-only | grep -Ei 'NMXAudio|AppleALC|AppleHDA|SimpleHDA|VoodooI2C|AW88399'
ioreg -r -c IOACPIPlatformDevice -l | grep -E 'acpi-path|_HID|_UID|_ADR|SPKR|HDEF'
ioreg -r -c VoodooI2CControllerNub -l
ioreg -r -c VoodooI2CDeviceNub -l
ioreg -r -c NMXAudioEngine -d 1 -l
ioreg -r -c AppleHDAEngineOutput -d 1 -l
system_profiler SPAudioDataType
/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' /Library/Extensions/NMXAudio.kext/Contents/Info.plist
codesign -dvvv /Library/Extensions/NMXAudio.kext 2>&1
```

输出不要直接上传；先删除身份路径、UUID、MAC 和其他设备标识。

## 不要做什么

- 不要仅凭 `ALC287` 判断功放/接线/固件相同。
- 不要把 Intel Y9000P 的整套 AppleALC/功放包直接复制到 AMD 机器。
- 不要同时叠 `NMXAudio`、`AppleALC`、`SimpleHDA`、`VoodooHDA`；先确认谁占用 HDA/amp。
- 不要在未备份时改 `VoodooI2C` 的 I2C 资源解析；触控板也走这条链路。
- 不要下载或再分发来源/许可不明的 NMXAudio release 二进制；其 BSD 源码许可不自动覆盖嵌入的 Apple-signed AppleHDA 二进制。

## 相关

- https://github.com/Ersiter/Legion-ALC287-AW88399-macOS
- https://github.com/acidanthera/AppleALC/pull/975
- https://github.com/GeekAudio/NMXAudio/releases/tag/v1.1.1
- https://github.com/laobamac/SimpleHDA
