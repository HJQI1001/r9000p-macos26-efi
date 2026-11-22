# 上游项目与版本

本仓库只包含脱敏后的配置、文档和可再分发的第三方 kext/驱动；不包含 Apple 镜像、NVIDIA 驱动包或 1401 应用。

| 组件 | 版本/来源 | 用途 |
|---|---|---|
| OpenCorePkg | 1.0.9 | 引导核心、OpenRuntime、OpenHfsPlus、ocvalidate |
| Lilu | 1.7.3 | 插件基础 |
| VirtualSMC | 1.3.9 | SMC 模拟、SMCBatteryManager |
| NVMeFix | 1.1.4 | NVMe 电源/兼容 |
| RestrictEvents | 1.1.7 | 更新/CPU 名称处理 |
| AppleMCEReporterDisabler | Acidanthera bugtracker | 关闭 AppleMCEReporter |
| USBToolBox / UTBDefault | 1.2.0 / 1.0 | USB 映射 |
| VoodooI2C / VoodooI2CHID | 2.9.1 | I2C 触控板/输入 |
| VoodooPS2Controller | 2.3.8 | PS/2 输入（本机未实际加载） |
| RTL812xLucy | 1.1.302 | RTL8125 有线网 |
| WTLWireless | 0.15.0 | MT7925 Wi-Fi 核心 |
| BlueToolFixup | 2.7.2 | 蓝牙修复依赖（公开 EFI 禁用） |
| LegionBtFix | 0.3.0 | 蓝牙补丁（公开 EFI 禁用） |
| BrightnessKeys | 1.0.3 | 亮度键事件 |
| AMFIPass | 1.4.1 | AMFI 兼容 |
| ForgedInvariant | 1.5.0 | AMD TSC 同步 |
| NullMoth NVIDIA Driver | 3.0（不随仓库分发） | RTX 5060 实验驱动 |
| 1401 | 3.0（不随仓库分发） | Windows/macOS 安装器 |

## 链接

- https://github.com/acidanthera/OpenCorePkg
- https://github.com/acidanthera/Lilu
- https://github.com/acidanthera/VirtualSMC
- https://github.com/acidanthera/NVMeFix
- https://github.com/acidanthera/RestrictEvents
- https://github.com/USBToolBox/kext
- https://github.com/VoodooI2C/VoodooI2C
- https://github.com/acidanthera/VoodooPS2
- https://github.com/Mieze/RTL812xLucy
- https://github.com/watchthelight-labs/WTLWireless
- https://github.com/watchthelight-labs/WTLLegionBtFix
- https://github.com/acidanthera/BrcmPatchRAM
- https://github.com/acidanthera/BrightnessKeys
- https://github.com/ChefKissInc/ForgedInvariant
- https://github.com/nullmoth/nvidia-macos-driver
- https://github.com/nullmoth/1401
- https://github.com/acidanthera/AppleALC
- https://github.com/Ersiter/Legion-ALC287-AW88399-macOS
- https://github.com/laobamac/SimpleHDA
- https://github.com/wsjj-official/EFI-2025Y9000P
- https://github.com/Royiii3/r9000p-adr10-hackintosh-notes
- https://github.com/corpnewt/GenSMBIOS
- https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/macserial
- https://github.com/nullmoth/nvidia-macos-driver/issues/429
- https://github.com/nullmoth/nvidia-macos-driver/issues/549

## 说明

- 版本来自测试机 EFI 的 Info.plist/发布包；升级时以各上游 release 为准。
- `HfsPlus.efi`/`apfs_aligned.efi` 是 Apple 二进制，已从公开仓库移除；公开 EFI 使用 OpenHfsPlus + OpenCore APFS jumpstart。
- `NullMothSafe.efi` 来源/许可不明确，已移除；NVIDIA 驱动卸载使用 1401 App 自身入口。
- 第三方许可全文见 `../LICENSES/`。