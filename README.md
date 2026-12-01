# Legion R9000P ADR10（83LV）macOS 26 OpenCore EFI

联想拯救者 R9000P 2025（R9000P ADR10 / 83LV）黑苹果记录与**脱敏后的公开 EFI 模板**。

维护者/仓库账号：`HJQI1001`。参考资料与上游链接统一列在 `docs/SOURCES.md`，各专题文档内也标注了对应来源。

> **这是非 Apple 硬件的实验项目，不是 Apple/NVIDIA 官方支持方案。**
> 公开 EFI 中的 SMBIOS 已清空；使用者必须生成自己的序列号、MLB、UUID 和 ROM。
> 仓库不包含 macOS 安装镜像、Apple 恢复镜像、NVIDIA 驱动包或任何 Apple 专有二进制。

## 当前状态

测试机环境：macOS 26.7.3（25G342），OpenCore 1.0.9 RELEASE，BIOS RLCN29WW，NullMoth 3.x。

| 项目 | 状态 | 说明 |
|---|---|---|
| 安装/启动 | ✅ | 从 U 盘 OpenCore 启动，已安装到内置 NVMe |
| 显卡 | ✅ 实验性 | RTX 5060 Laptop `10de:2d59`；驱动装在 `/Library`，不注入 EFI |
| Metal | ✅ | Metal 4；驱动不是 Apple/NVIDIA 官方支持 |
| **内屏** | ✅ **2560×1600 @ 240 Hz** | **原生模式，不需要 EDID override**；60 Hz 为保守回退 |
| HiDPI | ❌ 不可用 | 驱动未实现 scaler，三条路径均失败，见 `docs/DISPLAY-240HZ.md` |
| 亮度 | ⚠️ 硬件固定 + 软件调光 | 驱动写 DPCD 非原子，配置层无解 |
| 有线网络 | ✅ | RTL8125，en0 |
| **Wi-Fi** | ✅ **原生菜单可用** | 官方 WTLWireless 0.15.5 发行版，`mtkfe=native`；私人 Wi-Fi 地址已有解决方案，待上游更新 |
| **蓝牙** | ✅ **原生菜单可用** | 冷/热启动均 ready，A2DP 出声，0 份新增报告 |
| 音频 | ⚠️ 2.0 | ALC287 双高音；2× AW88399 低音功放未驱动 |
| 键盘/触控板 | ✅ | VoodooPS2 + VoodooI2C；亮度键映射需抓真实 HID usage |
| 摄像头/麦克风 | ✅ | UVC 识别、QuickTime 预览、麦克风电平均正常 |
| 电池 | ✅ | SMCBatteryManager |
| **合盖** | ✅ 不误判 | `SSDT-LID0` 令 `_LID` 恒为 1，系统不误判；屏幕仍随开合盖亮灭，但系统不进入睡眠 |
| 睡眠 | ❌ 关闭 | NVIDIA 无可靠唤醒路径，`SleepDisabled=1` |
| **Apple ID** | ❌ 未登录 | 认证能过、令牌不落地，指向设备身份层，见 `docs/APPLE-ID.md` |
| AirDrop / 隔空播放 | ❌ 待上游 | 驱动暂不创建 `awdl0`；已有解决方案，待上游更新 |
| WPA3 / 802.1X / 漫游 / 隐藏 SSID | ❌ | 驱动只实现 WPA2-PSK 4 次握手 |

## 硬件

| 部件 | 型号 / ID |
|---|---|
| 机型 | Lenovo Legion R9000P ADR10，83LV |
| CPU | AMD Ryzen 9 8945HX，16 核 / 32 线程 |
| 独显 | NVIDIA RTX 5060 Laptop，8 GB，`10de:2d59` |
| 内屏 | BOE NE160QDM-NZB，2560×1600，eDP，240 Hz |
| 核显 | Radeon 610M，`1002:164e`（无驱动） |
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
    ACPI/                 6 个 SSDT（含 SSDT-LID0.aml 与其 .dsl 源码）
    Drivers/              OpenRuntime.efi + OpenHfsPlus.efi
    Kexts/                18 个 kext 目录（24 个加载条目，含子插件）
    config.plist                  安装/首次进桌面用
    config-after-nvidia.plist     驱动装好后的日用配置
    config-logging.plist          排错用，写文件日志
docs/
  INSTALL.md              安装流程
  HARDWARE.md             硬件与 BIOS
  BOOT-ARGS.md            启动参数与 SIP/AMFI
  KEXTS.md                kext 清单、顺序与状态
  SMBIOS.md               生成自己的序列号/MLB/UUID/ROM
  APPLE-ID.md             Apple 服务边界与实测排查
  DISPLAY-240HZ.md        240 Hz 与 HiDPI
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

## 三份 config：先安装，再装显卡驱动

EFI **不能**包含 NullMoth/NVIDIA 的系统驱动；它们由 1401 Mac 安装到 macOS `/Library`。因此公开仓库提供三份配置：

| 文件 | 用途 | 关键差异 |
|---|---|---|
| `EFI/OC/config.plist` | 安装 macOS / 首次进桌面 | `Kernel/Block` 为空（保留 `IONDRVFramebuffer`）；无 NVIDIA 参数；AMFIPass 关闭；WTL 蓝牙三件套关闭；19 个 kext |
| `EFI/OC/config-after-nvidia.plist` | 驱动装好后的日用 | 排除 `IONDRVSupport`；带 `nvfb/nvaccel/...`、`amfi=0x80`；AMFIPass 开启；WTL 全开（含 `mtkfe=native mtknativeif=1`）；24 个 kext |
| `EFI/OC/config-logging.plist` | 临时排错 | 同日用配置，`Misc/Debug/Target=67` 写文件日志 |

**默认用 `config.plist` 安装。** 装好 macOS 后，用 1401 Mac 安装驱动；装完换成 `config-after-nvidia.plist`。

三份配置都包含 `SSDT-LID0.aml` 与配套的 `_LID → XLID` ACPI 补丁（DSDT 限定，5 字节唯一匹配），用于消除合盖误判。

**不要把 `config-after-nvidia` 用在未安装驱动的系统上**——它排除了 `IONDRVSupport`，没有 framebuffer 会黑屏。

## 快速开始

1. **生成自己的 SMBIOS**：按 `docs/SMBIOS.md`，用 `macserial` 或 GenSMBIOS 为 `MacBookPro16,2` 生成序列号和 MLB，再设置 UUID 与 en0 MAC。三份 config 里的四项都是 `0`。
2. **准备 U 盘/EFI**：把 `EFI/` 放到 FAT32 ESP；用同版本 `ocvalidate` 校验。
3. **BIOS**：Secure Boot 关、CSM 关；内屏走独显时设为 Discrete/dGPU。共享显存保持默认 512M，不要调到 4G（会挤压 PCI 地址空间）。
4. **安装 macOS 26**：使用自己合法获得的安装器/恢复镜像；仓库不附带 Apple 镜像。
5. **安装 NVIDIA 驱动**：按 `docs/INSTALL.md` 使用 1401 Mac；驱动装在 macOS `/Library`。不要把 NullMoth 的 kext 塞进 `EFI/OC/Kexts`。
6. **切换日用配置**：换成 `config-after-nvidia.plist`，确认 Wi-Fi 原生菜单与蓝牙。
7. **需要日志时**：临时使用 `config-logging.plist`；日志写入 EFI 卷根目录，排错后恢复日用配置。
8. **逐项验证**：先确认 60 Hz 桌面和冷启动，再试 240 Hz；HiDPI 与 Apple ID 不要作为日用前提。

## 与测试机私有 EFI 的差异

公开发行版为可再分发和脱敏做了以下改动：

- 拆成 **安装用 `config.plist`**、**驱动后 `config-after-nvidia.plist`** 和临时 `config-logging.plist`
- 四个 OpenCore EFI 二进制统一为同版本 RELEASE 包，避免 DEBUG/RELEASE 混用
- 删除 Apple 的 `HfsPlus.efi` 和 `apfs_aligned.efi`（Apple `apfs.efi`），改用 **OpenHfsPlus.efi + OpenCore 内置 APFS jumpstart**
- 删除来源/许可不明确的 `NullMothSafe.efi` 以及 `Misc/Tools` 中的恢复菜单
- 清空 SMBIOS 四项；清空个人 MAC、UUID、旧 config 备份和日志

**注意**：公开 EFI 与测试机私有 EFI **不是逐字节相同**。如果启动异常，优先检查是不是缺少 `HfsPlus.efi` / `apfs_aligned.efi`——这两项在私有 EFI 里存在，仓库因许可原因未包含。

## 致谢

这个项目能跑到现在，Wi-Fi 与蓝牙两块完全是站在别人肩上：

- **[@watchthelight](https://github.com/watchthelight)**（[watchthelight-labs](https://github.com/watchthelight-labs)）—— `WTLWireless` 与 `WTLLegionBtFix` 的作者。本机 Wi-Fi 原生菜单与蓝牙固件加载能跑通，关键来自他的直接指导：
  - Native 插件必须单独写 `Kernel/Add` 条目，配合 `mtkfe=native mtknativeif=1`，只放文件不会加载
  - 确认 `25G342` 与 `25G332` 使用相同内核布局，Native 可按 25G332 的 ABI 行匹配
  - `LegionBtFix` 0.3.0 用的是 masked byte window（LE own-address 43 字节、BT clock 51 字节），不是固定文件偏移，所以不存在"版本错位就崩"的问题
  - `Application Triggered Fault` 的**单次**报告不等于崩溃循环，要用 `bluetoothd` PID 与报告数量判断

  仓库内使用他的**官方 0.15.5 发行版**。发行版功能完整，暂时不能关闭「私人 Wi-Fi 地址」；这项已有解决方案，等上游更新后随正式版切换。

- **[@Yangcheng811](https://github.com/Yangcheng811)** —— 维护 `tahoe-wcl-ready-25g422` 分支。测试机的自建构建基于该分支并合并 PR #15，用于验证"关闭私人地址 → 使用出厂 MAC"这条路径。

- **NullMoth**（[nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) / [1401](https://github.com/nullmoth/1401)）—— RTX 5060 在 macOS 26 上的图形栈与安装工具。

- **Acidanthera**（OpenCore、Lilu、VirtualSMC、NVMeFix、RestrictEvents、BrightnessKeys、BlueToolFixup）、**VoodooI2C**、**Mieze**（RTL812xLucy）、**ChefKiss**（ForgedInvariant）、**AMD Vanilla** 团队。

完整版本与许可见 `THIRD-PARTY-NOTICES.md` 与 `LICENSES/`。

## 许可与免责声明

- 本项目原创文档与配置整理采用 MIT；第三方 kext、EFI 驱动、固件和工具保留各自许可，详见 `THIRD-PARTY-NOTICES.md` 与 `LICENSES/`。
- macOS 安装在非 Apple 硬件上违反 Apple 的软件许可条款；本项目仅供学习、研究和个人实验。
- 不提供任何担保；不保证 Apple ID、iMessage、AirDrop、睡眠、音频功放、HiDPI 可用。
- 不包含 Apple 恢复镜像、Apple 专有二进制、NVIDIA 驱动包或任何个人身份信息。
- 不要使用别人的序列号/MLB；不要上传自己的 Apple ID、SMBIOS 或原始日志到公开仓库。
