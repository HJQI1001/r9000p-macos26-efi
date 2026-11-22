# Legion R9000P ADR10（83LV）macOS 26 OpenCore EFI

联想拯救者 R9000P 2025（R9000P ADR10 / 83LV）黑苹果记录与**脱敏后的公开 EFI 模板**。

维护者/仓库账号：`HJQI1001`。参考资料与上游链接统一列在 `docs/SOURCES.md`，各专题文档内也标注了对应来源。

> **这是非 Apple 硬件的实验项目，不是 Apple/NVIDIA 官方支持方案。**
> 公开 EFI 中的 SMBIOS 已清空；使用者必须生成自己的序列号、MLB、UUID 和 ROM。
> 仓库不包含 macOS 安装镜像、Apple 恢复镜像、NVIDIA 驱动包或任何 Apple 专有二进制。

## 当前状态

测试机环境：macOS 26.7.3（25G342），OpenCore 1.0.9，BIOS RLCN29WW。

| 项目 | 状态 | 说明 |
|---|---|---|
| 安装/启动 | ✅ | 从 U 盘 OpenCore 启动，已安装到内置 NVMe |
| 显卡 | ✅ 实验性 | RTX 5060 Laptop `10de:2d59`，通过 1401 + NullMoth 第三方驱动加载 |
| Metal | ✅ | Metal 4；驱动不是 Apple/NVIDIA 官方支持 |
| 内屏 | ✅ 2560×1600 @ 60 Hz | 稳定默认；240 Hz 实验性，见 `docs/DISPLAY-240HZ.md` |
| 有线网络 | ✅ | RTL8125，en0 |
| Wi-Fi | ✅ 基本连接 | WTLWireless 核心，`mtkwifi` CLI；25G342 没有原生 Wi-Fi 菜单 |
| 蓝牙 | ❌ 关闭 | 相关 kext 保留但禁用；`bluetoothd` 兼容性问题未解决 |
| 音频 | ✅ 立体声 | 1401 安装的 NMXAudio；低音功放未驱动 |
| 键盘/触控板 | ✅ | I2C 链路；亮度键使用 Consumer 页映射 |
| 电池 | ✅ | SMCBatteryManager |
| 睡眠 | ❌ 关闭 | NVIDIA 驱动唤醒不稳定 |
| Apple ID/iServices | ⚠️ | 需要使用者自己的有效身份；不保证服务可用 |

## 硬件

| 部件 | 型号 / ID |
|---|---|
| 机型 | Lenovo Legion R9000P ADR10，83LV |
| CPU | AMD Ryzen 9 8945HX，16 核 / 32 线程 |
| 独显 | NVIDIA RTX 5060 Laptop，8 GB，`10de:2d59` |
| 内屏 | BOE NE160QDM-NZB，2560×1600，eDP |
| 核显 | Radeon 610M，`1002:164e` |
| 有线 | Realtek RTL8125，`10ec:8125` |
| 无线 | MediaTek MT7925，`14c3:7925` |
| 蓝牙 | MT7925 USB 半区，`0489:e111` |
| 音频 | ALC287 `10ec:0287` + 2× AW88399，I2C `0x34/0x35` |
| 触控板 | I2C HID `FTCS0038` |

## 仓库结构

```text
EFI/
  BOOT/BOOTx64.efi
  OC/
    ACPI/                 5 个 SSDT
    Drivers/              OpenRuntime.efi + OpenHfsPlus.efi
    Kexts/                18 个 kext 目录
    config.plist          安装/首次进桌面用（安全默认，未启用 NVIDIA 参数）
    config-after-nvidia.plist  1401 装完 NVIDIA 驱动后的参考配置
docs/
  INSTALL.md              安装流程
  HARDWARE.md             硬件与 BIOS
  BOOT-ARGS.md            启动参数与 SIP/AMFI
  KEXTS.md                kext 清单、顺序与状态
  SMBIOS.md               生成自己的序列号/MLB/UUID/ROM
  APPLE-ID.md             Apple 服务边界
  DISPLAY-240HZ.md        240 Hz 采证与实验结论
  AUDIO.md                ALC287 / AW88399 状态
  WIFI-BLUETOOTH.md       MT7925 / WTLWireless 状态
  TROUBLESHOOTING.md      踩坑与误判
  ROLLBACK.md             回退手册
  SOURCES.md              上游项目与版本
  PROJECT-LOG.md          脱敏后的项目时间线
SANITIZATION.md           公开前删除了什么
THIRD-PARTY-NOTICES.md    第三方组件、版本、来源和许可
LICENSES/                 许可全文
```

## 两份 config：先安装，再装显卡驱动

EFI **不能**包含 NullMoth/NVIDIA 的系统驱动；它们由 1401 Mac 安装到 macOS `/Library`。因此公开仓库提供两份配置：

| 文件 | 用途 | 关键差异 |
|---|---|---|
| `EFI/OC/config.plist` | 安装 macOS / 首次进桌面 | 不排除 `IONDRVSupport`，不带 NVIDIA boot-args，AMFIPass 关闭 |
| `EFI/OC/config-after-nvidia.plist` | 1401 装完驱动后的参考 | 排除 `IONDRVSupport`，带 `nvfb/nvaccel/...`、`amfi=0x80`，AMFIPass 开启 |

**默认使用 `config.plist` 安装。** 装好 macOS 后，用 1401 Mac 安装驱动；1401 会在这份 config 上增加 NVIDIA 参数和 `IONDRVSupport` 排除。不要把 `config-after-nvidia.plist` 用在未安装驱动的系统上，否则可能因没有固件帧缓冲而黑屏。

## 快速开始

1. **生成自己的 SMBIOS**：按 `docs/SMBIOS.md`，使用 `macserial` 或 GenSMBIOS 为 `MacBookPro16,2` 生成序列号和 MLB，再设置 UUID 与 en0 MAC。两份 config 里的四项都是占位值。
2. **准备 U 盘/EFI**：把 `EFI/` 放到 FAT32 ESP；使用同版本 `ocvalidate` 校验。默认 `config.plist` 是安装安全配置。
3. **BIOS**：Above 4G Decoding 开、CSM 关、Secure Boot 关；内屏走独显时设为 Discrete/dGPU。其他项不要照搬。
4. **安装 macOS 26**：使用自己合法获得的安装器/恢复镜像；仓库不附带 Apple 镜像。
5. **安装 NVIDIA 驱动**：按 `docs/INSTALL.md` 使用 1401 Mac；驱动安装在 macOS `/Library`，不注入 EFI。不要把 NullMoth 的 kext 塞进 `EFI/OC/Kexts`。
6. **逐项验证**：先确认 60 Hz 桌面稳定，再看 Wi-Fi/音频/Apple ID；240 Hz 属于实验项，不要作为日用前提。

## 与测试机私有 EFI 的差异

公开发行版为了可再分发、可安装和脱敏，做了以下改动：

- 拆成 **安装用 `config.plist`** 和 **驱动后参考 `config-after-nvidia.plist`**；默认配置不排除 `IONDRVSupport`，不带 NVIDIA 专用参数。
- 删除 Apple 的 `HfsPlus.efi` 和 `apfs_aligned.efi`（Apple `apfs.efi`），改用 **OpenHfsPlus.efi + OpenCore 内置 APFS jumpstart**。
- 删除来源/许可不明确的 `NullMothSafe.efi` 以及 `Misc/Tools` 中的两个 1401 恢复菜单。NVIDIA 驱动卸载请使用 1401 App 自己的入口。
- 清空 SMBIOS 四项；清空个人 MAC、UUID、旧 config 备份和日志。

这意味着公开 EFI 与测试机私有 EFI **不是逐字节相同**。首次使用请从 60 Hz 桌面和有线网络开始验证；不要直接用于生产机器。

## 许可与免责声明

- 本项目原创文档与配置整理采用 MIT；第三方 kext、EFI 驱动、固件和工具保留各自许可，详见 `THIRD-PARTY-NOTICES.md` 与 `LICENSES/`。
- macOS 安装在非 Apple 硬件上违反 Apple 的软件许可条款；本项目仅供学习、研究和个人实验。
- 不提供任何担保；不保证 Apple ID、iMessage、AirDrop、睡眠、音频功放、240 Hz 或 NVIDIA 驱动可用。
- 不包含 Apple 恢复镜像、Apple 专有二进制、NVIDIA 驱动包或任何个人身份信息。
- 不要使用别人的序列号/MLB；不要上传自己的 Apple ID、SMBIOS 或原始日志到公开仓库。