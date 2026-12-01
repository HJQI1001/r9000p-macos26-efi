# Kext 清单与顺序

公开 EFI 保留测试机的 18 个 kext 目录、24 条 `Kernel/Add` 记录（安装版 19 条启用，驱动后版 24 条全部启用）。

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
| 10 | `VirtualSMC.kext` | 启用 | 1.3.9 本地 commit build；上游最新可见 tag 为 1.3.8，来源/运行时版本待核 |
| 11 | `NVMeFix.kext` | 启用 | 1.1.4 |
| 12 | `RestrictEvents.kext` | 启用 | 1.1.7 |
| 13 | `UTBDefault.kext` | 启用 | 1.0；USB 临时映射 |
| 14 | `VoodooI2C.kext` | 启用 | 2.9.1；触摸板 |
| 15 | `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext` | 启用（未实际加载） | 2.3.8 |
| 16 | `SMCBatteryManager.kext` | 启用 | VirtualSMC 1.3.9 组件 |
| 17 | `VoodooI2CHID.kext` | 启用 | 1.0（独立 bundle 版本；不要与 VoodooI2C 2.9.1 混为同一版本） |
| 18 | `AMFIPass.kext` | 安装 config 禁用 / 驱动后启用 | 1.4.1；配合 `amfi=0x80` |
| 19 | `WTLWireless.kext` | 启用 | 0.15.5 官方发行版；MT7925 Wi-Fi 核心 |
| 20 | `WTLWireless.kext/Contents/PlugIns/WTLWirelessNative.kext` | 驱动后启用，安装版禁用 | 0.15.5；原生 Wi-Fi 菜单，`MinKernel 25.0.0` / `MaxKernel 25.99.99` |
| 21 | `BlueToolFixup.kext` | 驱动后启用，安装版禁用 | 2.7.2；蓝牙依赖 |
| 22 | `LegionBtFix.kext` | 驱动后启用，安装版禁用 | 0.3.0；MT7925 BLE masked-window 补丁 |
| 23 | `WTLWireless.kext/Contents/PlugIns/WTLWirelessBt.kext` | 驱动后启用，安装版禁用 | 0.15.5；蓝牙固件加载，`MinKernel 21.0.0` |
| 24 | `BrightnessKeys.kext` | 启用 | 1.0.3；亮度键事件 |

## 安装版与驱动后版

- `config.plist` 是安装安全版：`IONDRVSupport` 不排除，NVIDIA boot-args 不启用，AMFIPass 关闭。
- `config-after-nvidia.plist` 是 1401 驱动后的参考：`IONDRVSupport` 排除，NVIDIA/AMFI 参数启用，AMFIPass 开启。
- `config-logging.plist` 继承驱动后配置，仅把 `Target` 设为 65、重新开启 `SysReport`，用于临时文件日志。
- 三份 config 的 kext 顺序和 ACPI 保持一致；不要在没有 NVIDIA 驱动时使用驱动后或日志配置。

## 顺序说明

- `Lilu.kext` 必须在插件之前；`ForgedInvariant.kext` 紧随其后。
- `WTLWireless.kext` 是核心；它的 Native/BT 插件需要各自的 `Kernel/Add` 条目，不能只放文件。
- `VoodooI2C.kext` 的插件顺序必须保持：Services → GPIO → Input，然后核心/其他 I2C 条目。
- 蓝牙三件套顺序必须是 `BlueToolFixup` → `LegionBtFix` → `WTLWirelessBt`，且全部在 `Lilu` 之后。`LegionBtFix` 用 masked byte window 匹配，不是固定偏移；`bluetoothd` 出现**单次** `Application Triggered Fault` 属正常，用 PID 是否变化判断是不是崩溃循环。

## 为什么包含 ForgedInvariant

测试机在移除 `cpus=1` 后，两份 panic 分别在 RTL8125 `outputStart` 和不含 RTL812xLucy 帧的 `ifnet_attach/if_qflush` 路径命中 `fq_codel` 的 `now >= *pkt_enq_time`。这指向 AMD 多核 TSC/单调时间问题，但没有证明 RTL812xLucy 是唯一根因。

当前保留 `ForgedInvariant` 1.5.0、Lilu 在前、无 `cpus=`、无 `-FIPeriodic`、`TscSyncTimeout=0`。AMD Family 17h+ 路径使用 `MSR_HWCR` bit 21、`LockTscToCurrentP0` 并直接同步 `MSR_TSC`；`TSC_ADJUST: Unavailable` 是预期信息。banner 只证明初始化，不能证明运行时各核完全对齐。

三条 non-monotonic-time 补丁中，Visual Count 3（至 25.99.99）与 laobamac Count 2（25.4.0 起）在 Darwin 25.6.0 适用；旧 Visual Count 2 止于 25.3.99，候选版已禁用。不要在未做对照测试时把这三条都当冗余补丁删除。

## 许可

每个 kext 的版本、上游和许可见 `../THIRD-PARTY-NOTICES.md`；许可证全文在 `../LICENSES/`。不要把第三方 kext 单独再分发而不附许可。

## 来源

- OpenCorePkg：https://github.com/acidanthera/OpenCorePkg
- ForgedInvariant：https://github.com/ChefKissInc/ForgedInvariant
- 各 Acidanthera kext：Lilu / VirtualSMC / NVMeFix / RestrictEvents / BrightnessKeys / VoodooPS2
- RTL812xLucy：https://github.com/Mieze/RTL812xLucy
- WTLWireless：https://github.com/watchthelight-labs/WTLWireless
- WTLWireless 0.15.5：https://github.com/watchthelight-labs/WTLWireless/releases/tag/0.15.5
- AMD Vanilla：https://github.com/AMD-OSX/AMD_Vanilla
- VoodooI2C：https://github.com/VoodooI2C/VoodooI2C