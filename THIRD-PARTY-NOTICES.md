# 第三方组件、版本与许可

本仓库的 EFI 包含上游开源项目的二进制/配置整理。各组件保留自己的许可；本项目原创文档与整理采用 MIT。

| 组件 | 版本 | 上游 | 许可 |
|---|---|---|---|
| OpenCorePkg（OpenCore/OpenRuntime/OpenHfsPlus） | 1.0.9 | https://github.com/acidanthera/OpenCorePkg | BSD-3-Clause |
| Lilu | 1.7.3 | https://github.com/acidanthera/Lilu | BSD-3-Clause |
| VirtualSMC / SMCBatteryManager | 1.3.9 | https://github.com/acidanthera/VirtualSMC | BSD-3-Clause |
| NVMeFix | 1.1.4 | https://github.com/acidanthera/NVMeFix | BSD-3-Clause |
| RestrictEvents | 1.1.7 | https://github.com/acidanthera/RestrictEvents | BSD-3-Clause |
| BrightnessKeys | 1.0.3 | https://github.com/acidanthera/BrightnessKeys | BSD-3-Clause |
| AMFIPass | 1.4.1 | https://github.com/dortania/OpenCore-Legacy-Patcher | BSD-3-Clause |
| AppleMCEReporterDisabler | — | Acidanthera bugtracker | 上游未单独给出明确许可文件；保留原样，若再分发请自行核对 |
| USBToolBox / UTBDefault | 1.2.0 / 1.0 | https://github.com/USBToolBox/kext | MIT |
| VoodooI2C / VoodooI2CHID | 2.9.1 | https://github.com/VoodooI2C/VoodooI2C | GPL-3.0 |
| VoodooPS2Controller | 2.3.8 | https://github.com/acidanthera/VoodooPS2 | APSL-2.0 |
| RTL812xLucy | 1.1.302 | https://github.com/Mieze/RTL812xLucy | GPL-2.0 |
| WTLWireless | 0.15.0 | https://github.com/watchthelight-labs/WTLWireless | ISC + MediaTek 固件许可 |
| BlueToolFixup | 2.7.2 | https://github.com/acidanthera/BrcmPatchRAM | GPL-2.0 |
| LegionBtFix | 0.3.0 | https://github.com/watchthelight-labs/WTLLegionBtFix | GPL-2.0 |
| ForgedInvariant | 1.5.0 | https://github.com/ChefKissInc/ForgedInvariant | ChefKiss Open Knowledge License v1 |
| NullMoth NVIDIA Driver | 3.0 | https://github.com/nullmoth/nvidia-macos-driver | **不随本仓库分发**；按上游许可获取 |
| 1401 | 3.0 | https://github.com/nullmoth/1401 | **不随本仓库分发** |

## 明确未包含

- Apple `HfsPlus.efi`、Apple `apfs.efi`/`apfs_aligned.efi`
- `NullMothSafe.efi`（来源/许可不明确）
- macOS 安装/恢复镜像
- NVIDIA 驱动、GSP 固件、1401 安装器
- 个人日志、SMBIOS、EDID override 二进制

## 许可文本

标准许可全文参见 `LICENSES/`：

- `BSD-3-Clause-OpenCore.txt`
- `MIT.txt`
- `GPL-2.0.txt`
- `GPL-3.0.txt`
- `APSL-2.0-VoodooPS2.txt`
- `WTLWireless-LICENSE.txt` / `WTLWireless-NOTICE.md`
- `BSD-3-Clause-Clear-mt76.txt` / `BSD-3-Clause-Clear-itlmt7925.txt`
- `LICENCE.mediatek`（WTLWireless 固件）
- `ChefKiss-Open-Knowledge-License-v1.md`

如果某个上游作者希望调整收录方式，请开 issue；会按原作者要求移除/替换。

## 注意

- 许可是按上游发布包和公开仓库整理的，不构成法律意见。
- 不要把本仓库的二进制用于商业再分发；各组件许可可能比 MIT 更严格。
- Apple、NVIDIA、Lenovo 的商标和版权归各自权利人。