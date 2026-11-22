# 许可文本索引

本目录保存公开 EFI 中第三方组件的许可文本/来源。许可归属以各上游为准。

| 文件 | 适用组件 |
|---|---|
| `BSD-3-Clause-OpenCore.txt` | OpenCorePkg、OpenRuntime、OpenHfsPlus，以及 Lilu、VirtualSMC、NVMeFix、RestrictEvents、BrightnessKeys、AMFIPass 的 BSD-3-Clause 条款（各项目版权归上游） |
| `MIT.txt` | 本项目原创文档，以及 USBToolBox/UTBDefault 的 MIT 条款 |
| `GPL-2.0.txt` | RTL812xLucy、BlueToolFixup、LegionBtFix |
| `GPL-3.0.txt` | VoodooI2C / VoodooI2CHID |
| `APSL-2.0-VoodooPS2.txt` | VoodooPS2Controller |
| `WTLWireless-LICENSE.txt` / `WTLWireless-NOTICE.md` | WTLWireless |
| `LICENCE.mediatek` | WTLWireless 内含的 MediaTek 固件 |
| `BSD-3-Clause-Clear-mt76.txt` / `BSD-3-Clause-Clear-itlmt7925.txt` | WTLWireless 的 mt76 / itlmt7925 派生部分 |
| `ChefKiss-Open-Knowledge-License-v1.md` | ForgedInvariant |

## 未包含的组件

- Apple `HfsPlus.efi` / `apfs_aligned.efi`：未分发。
- NullMoth NVIDIA Driver / 1401：未分发，按上游许可获取。
- NullMothSafe.efi：未分发。
- AppleMCEReporterDisabler 没有单独许可文本；已在 `THIRD-PARTY-NOTICES.md` 标注。

如果上游许可文本缺失或版本不一致，以对应上游 release 为准；请开 issue 指出。