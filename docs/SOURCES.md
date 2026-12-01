# 上游项目与版本

本仓库只包含脱敏后的配置、文档和可再分发的第三方 kext/驱动；不包含 Apple 镜像、NVIDIA 驱动包或 1401 应用。

| 组件 | 版本/来源 | 用途 |
|---|---|---|
| OpenCorePkg | 1.0.9 RELEASE 开发快照 | 引导核心、OpenRuntime、OpenHfsPlus、ocvalidate；官方最新 release 仍为 1.0.8 |
| Lilu | 1.7.3 本地 commit build | 插件基础；上游最新可见 tag 1.7.2 |
| VirtualSMC | 1.3.9 本地 commit build | SMC 模拟、SMCBatteryManager；上游最新可见 tag 1.3.8 |
| NVMeFix | 1.1.4 | NVMe 电源/兼容 |
| RestrictEvents | 1.1.7 | 更新/CPU 名称处理 |
| AppleMCEReporterDisabler | Acidanthera bugtracker | 关闭 AppleMCEReporter |
| USBToolBox / UTBDefault | 1.2.0 / 1.0 | USB 映射 |
| VoodooI2C / VoodooI2CHID | 2.9.1 / 1.0 | I2C 触控板/输入 |
| VoodooPS2Controller | 2.3.8 | PS/2 输入（本机未实际加载） |
| RTL812xLucy | 1.1.302 | RTL8125 有线网 |
| WTLWireless | **仓库内 0.15.5 官方发行版** | MT7925 Wi-Fi 核心 + Native 原生菜单 + BT 固件加载；私人地址写回等上游 PR #15 |
| BlueToolFixup | 2.7.2 | 蓝牙修复依赖（公开 EFI 禁用） |
| LegionBtFix | 0.3.0 | 蓝牙补丁（公开 EFI 禁用）；25G342 补丁点未验证 |
| NMXAudio | 测试机安装版本/来源未核实 | 基础音频；不随 EFI 分发 |
| AppleALC AW88399 PR | #975 open | Intel 83F5 参考，未合并，不能直接用于 83LV |
| BrightnessKeys | 1.0.3 | 亮度键事件 |
| AMFIPass | 1.4.1 | AMFI 兼容 |
| ForgedInvariant | 1.5.0 | AMD TSC 同步 |
| NullMoth NVIDIA Driver | 测试机 3.0；上游 3.1 为升级候选（不随仓库分发） | RTX 5060 实验驱动 |
| 1401 | 测试机 3.0；上游 3.1 为升级候选（不随仓库分发） | macOS 内安装/卸载驱动，不重建 EFI |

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
- https://github.com/watchthelight （作者个人主页）
- https://github.com/Yangcheng811/WTLWireless （`tahoe-wcl-ready-25g422` 分支，PR #15 测试构建）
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
- https://github.com/nullmoth/nvidia-macos-driver/issues/633
- https://github.com/nullmoth/nvidia-macos-driver/releases/tag/v3.1
- https://github.com/nullmoth/1401/releases/tag/v3.1
- https://github.com/watchthelight-labs/WTLWireless/releases/tag/0.15.5
- https://github.com/GeekAudio/NMXAudio/releases/tag/v1.1.1
- https://github.com/acidanthera/AppleALC/pull/975
- https://github.com/AMD-OSX/AMD_Vanilla
- https://usb.org/sites/default/files/hut1_7.pdf
- https://developer.apple.com/documentation/avfoundation/requesting-authorization-to-capture-and-save-media

## 说明

- 版本来自测试机 EFI 的 Info.plist/发布包；升级时以各上游 release 为准。标注为 commit build 的版本在上游没有对应 release tag，不能把版本号本身当来源证明。
- OpenCore 1.0.9 是开发快照；本地 ZIP 与 Dortania 2026-11-08 构建摘要不同，精确构建来源未独立验证。不要盲目降级到 1.0.8。
- `HfsPlus.efi`/`apfs_aligned.efi` 是 Apple 二进制，已从公开仓库移除；公开 EFI 使用 OpenHfsPlus + OpenCore APFS jumpstart。
- `NullMothSafe.efi` 来源/许可不明确，已移除；NVIDIA 驱动卸载使用 1401 App 自身入口。
- 第三方许可全文见 `../LICENSES/`。