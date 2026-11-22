# Kext 清单与顺序

公开 EFI 保留测试机的 18 个 kext 目录、23 条 `Kernel/Add` 记录（其中蓝牙三件套和部分 PS2 条目关闭/未实际加载）。

| # | BundlePath | 状态 | 版本/用途 |
|---|---|---|---|
| 1 | `Lilu.kext` | 启用 | 1.7.3；插件基础 |
| 2 | `ForgedInvariant.kext` | 启用 | 1.5.0；AMD TSC 同步 |
| 3 | `AppleMCEReporterDisabler.kext` | 启用 | 关闭 AppleMCEReporter |
| 4 | `RTL812xLucy.kext` | 启用 | 1.1.302；RTL8125 有线网 |
| 5 | `USBToolBox.kext` | 启用 | 1.2.0；USB 映射基础 |
| 6 | `VoodooPS2Controller.kext` | 启用（未实际加载） | 2.3.8；本机键盘走 I2C |
| 7 | `VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext` | 启用 | 2.9.1 |
| 8 | `VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext` | 启用 | 2.9.1 |
| 9 | `VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext` | 启用 | 2.9.1 |
| 10 | `VirtualSMC.kext` | 启用 | 1.3.9 |
| 11 | `NVMeFix.kext` | 启用 | 1.1.4 |
| 12 | `RestrictEvents.kext` | 启用 | 1.1.7 |
| 13 | `UTBDefault.kext` | 启用 | 1.0；USB 临时映射 |
| 14 | `VoodooI2C.kext` | 启用 | 2.9.1；触摸板 |
| 15 | `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext` | 启用（未实际加载） | 2.3.8 |
| 16 | `SMCBatteryManager.kext` | 启用 | VirtualSMC 1.3.9 组件 |
| 17 | `VoodooI2CHID.kext` | 启用 | 2.9.1 |
| 18 | `AMFIPass.kext` | 安装 config 禁用 / 驱动后启用 | 1.4.1；配合 `amfi=0x80` |
| 19 | `WTLWireless.kext` | 启用 | 0.15.0；MT7925 Wi-Fi 核心 |
| 20 | `BlueToolFixup.kext` | 禁用 | 2.7.2；蓝牙依赖 |
| 21 | `LegionBtFix.kext` | 禁用 | 0.3.0；25G342 上会导致 bluetoothd 崩溃 |
| 22 | `WTLWireless.kext/Contents/PlugIns/WTLWirelessBt.kext` | 禁用 | 0.15.0；蓝牙固件加载 |
| 23 | `BrightnessKeys.kext` | 启用 | 1.0.3；亮度键事件 |

## 安装版与驱动后版

- `config.plist` 是安装安全版：`IONDRVSupport` 不排除，NVIDIA boot-args 不启用，AMFIPass 关闭。
- `config-after-nvidia.plist` 是 1401 驱动后的参考：`IONDRVSupport` 排除，NVIDIA/AMFI 参数启用，AMFIPass 开启。
- 两份 config 中除上述差异外，kext 顺序和 ACPI 保持一致；不要在没有 NVIDIA 驱动时使用后者。

## 顺序说明

- `Lilu.kext` 必须在插件之前；`ForgedInvariant.kext` 紧随其后。
- `WTLWireless.kext` 是核心；它的 Native/BT 插件需要各自的 `Kernel/Add` 条目，不能只放文件。
- `VoodooI2C.kext` 的插件顺序必须保持：Services → GPIO → Input，然后核心/其他 I2C 条目。
- 蓝牙三件套在当前 25G342 上禁用；不要只看 `MtkBtState=ready`，还要看系统 `bluetoothd` 是否稳定。

## 为什么包含 ForgedInvariant

测试机在移除 `cpus=1` 后，全核网络栈出现过 `fq_codel` 的 `now >= *pkt_enq_time` panic；公开同类案例指向 AMD 多核 TSC 不同步。`ForgedInvariant` 在启动早期同步各线程 TSC，当前 EFI 已加入。它不是 Apple 官方组件；若你的 CPU/系统版本不匹配，先确认加载状态，不要把它当万能修复。

## 许可

每个 kext 的版本、上游和许可见 `../THIRD-PARTY-NOTICES.md`；许可证全文在 `../LICENSES/`。不要把第三方 kext 单独再分发而不附许可。

## 来源

- OpenCorePkg：https://github.com/acidanthera/OpenCorePkg
- ForgedInvariant：https://github.com/ChefKissInc/ForgedInvariant
- 各 Acidanthera kext：Lilu / VirtualSMC / NVMeFix / RestrictEvents / BrightnessKeys / VoodooPS2
- RTL812xLucy：https://github.com/Mieze/RTL812xLucy
- WTLWireless：https://github.com/watchthelight-labs/WTLWireless
- VoodooI2C：https://github.com/VoodooI2C/VoodooI2C