# 安装流程

> 这是面向同型号/相近硬件的流程记录，不是通用一键安装器。仓库不包含 macOS 安装镜像、Apple 恢复镜像、NVIDIA 驱动包或 1401 应用。

## 0. 准备

- 一台 R9000P ADR10（83LV）或硬件非常接近的机器
- 一个可被擦除的 U 盘（FAT32，建议 ≥ 16 GB）
- 合法获得的 macOS 26 安装器/恢复镜像
- Windows 侧备份 EFI、重要数据和原厂恢复介质
- 阅读本文后再操作；所有操作自担风险

## 1. 准备 EFI

1. 按 `SMBIOS.md` 为 `MacBookPro16,2` 生成**自己的**序列号、MLB、UUID 和 ROM。
2. 把本仓库 `EFI/` 放到 U 盘的 ESP；建议目录为 `EFI/BOOT` 和 `EFI/OC`。
3. **默认使用 `EFI/OC/config.plist`**：它是安装安全配置，不排除 `IONDRVSupport`、不带 NVIDIA 专用 boot-args，AMFIPass 关闭。
4. `EFI/OC/config-after-nvidia.plist` 只是 1401 装完驱动后的参考，**不要在未安装驱动时直接使用**。
5. `EFI/OC/config-logging.plist` 也是驱动后配置，仅供临时排错；日志写入 EFI 卷根目录，用后恢复日用文件。
6. 用与 OpenCore 同版本的 `ocvalidate` 校验你实际使用的那份 config。
7. 保留一份可启动的旧 EFI 备份；不要直接覆盖唯一可启动的 U 盘。

公开 EFI 与测试机私有 EFI 的差异见根目录 README：三份 config、OpenHfsPlus + OpenCore APFS jumpstart、未包含 Apple `HfsPlus.efi`/`apfs_aligned.efi` 和 NullMothSafe 工具。

## 2. BIOS

按 `HARDWARE.md` 设置 Above 4G、CSM、Secure Boot 和显卡模式。保存后从 U 盘启动。

不要在第一次启动时同时改 CPU 参数、显卡模式、Wi-Fi 和蓝牙。一次只改一组。

## 3. 安装 macOS

1. 从 OpenCore 菜单选择 macOS 安装器/恢复环境。
2. 在磁盘工具中只处理为 macOS 准备的分区；不要格式化 Windows/数据分区。
3. 安装 macOS 26；安装过程会自动重启多次。
4. 第一次进入系统时，如果卡在 Setup Assistant，不要盲目重建账户；先记录停在哪一步和日志。
5. 保留 U 盘；后续启动仍需要它，直到你明确把 EFI 迁移到内置 ESP。

## 4. NVIDIA 驱动（1401 + NullMoth）

本仓库**不包含** NullMoth/1401 二进制。按上游发布页获取：

- https://github.com/nullmoth/nvidia-macos-driver/releases
- https://github.com/nullmoth/1401

测试机已使用 1401 Mac 3.0 + NullMoth 3.0；上游 3.1 已发布，但本机尚未升级验证。流程要点：

1. 进入已安装的 macOS 桌面，保持启动 U 盘插着。
2. 打开 1401 Mac App；确认 `Get the driver` 找到驱动且校验和正确。
3. 点 `Show me the changes`，检查它准备修改的 OpenCore 配置和 SIP/AMFI/IONDRVSupport 变更；不要盲点。
4. 如果启动分区不能确认，手动选择当前 U 盘的 `EFI/OC/config.plist`；不要选择 Windows ESP。
5. 首次运行可能只写 SIP 设置并提示重启；第二轮才安装驱动。以日志中的 `driver installed` 为准。
6. 驱动文件安装在 macOS `/Library`，不要同时把 NVRM/NVAccel/NVRMFB/NVRMAGDC 注入 `EFI/OC/Kexts`。
7. 首次 GPU 启动可能停留一段时间；先确认四个 NullMoth kext 和 Metal 设备，再测试高刷/睡眠。
8. 1401 会把当前 `config.plist` 推进到“驱动后”状态：加入 `nvfb/nvaccel/...`、`amfi` 参数和 `IONDRVSupport` 排除。成功后可与 `config-after-nvidia.plist` 对照，但不要直接用参考文件覆盖，否则可能丢失你刚生成的 SMBIOS。

### 是否升级到 3.1

3.1 修复登录窗口 VFX 循环、driver second-start、shader compiler 和 macOS 26 Ryzen laptop power-profile helper 问题。如果当前 60 Hz 冷启动稳定，它不是必须立即升级；如果反复出现 GPU 已启动但 accelerator/display stack 不启动，可作为独立维护升级。

升级前必须有可验证的 EFI 备份、无 NVIDIA 启动入口和不依赖 USB 的 Recovery 路径；用 1401 自身备份/卸载流程，一次只改驱动版本。不要删除 `nullmoth-nv-starts` 绕过 boot guard，也不要把 3.1 当作 240 Hz 修复。

### 为什么 EFI 里没有 NVIDIA 驱动

NullMoth 的 NVRM/NVAccel/NVRMFB/NVRMAGDC 是安装在 macOS `/Library` 的系统 kext，不是 `EFI/OC/Kexts` 里的注入 kext。EFI 只负责准备 boot-args、SIP/AMFI 和显示策略；驱动必须由 1401 在 macOS 内安装。把驱动塞进 EFI 不会生效，也会破坏系统更新/回滚路径。

## 5. post-install

- 有线网络：确认 en0 是 RTL8125；不要把 Wi-Fi 当成 en0。
- Wi-Fi：仓库内 0.15.5 官方发行版已支持原生菜单，需要 `Kernel/Add` 的 Native 条目 + `mtkfe=native mtknativeif=1`；私人 Wi-Fi 地址已有解决方案，待上游更新，见 `WIFI-BLUETOOTH.md`。
- 蓝牙：三件套已启用（`BlueToolFixup` → `LegionBtFix` → `WTLWirelessBt`），冷/热启动都有实测数据；单次 `Application Triggered Fault` 属正常。
- 音频：1401 可能安装 NMXAudio；不要同时叠 AppleALC/SimpleHDA/VoodooHDA，AW88399 低音炮尚无 83LV 可用实现。
- 摄像头/麦克风：TCC 与 AMFI 分开排查；先检查 USB、应用 usage keys/entitlements 和隐私开关。
- 240 Hz 已原生可用（模式表直接列出，不需要 EDID override）；HiDPI 不可用，Apple ID 仍在排查。三者分别见对应文档，不要在一次重启里叠加。
- 冷启动：NVIDIA/AMD 组合在热重启后可能出现 CPU/IPI 超时或 USB 掉枚举；测试时优先完整关机再开机。

## 6. 失败时

先保留当前配置和日志，再回退。不要用 `Reset NVRAM`、改 Windows 时间、格式化磁盘作为第一反应。详见 `ROLLBACK.md`。

## 来源

- OpenCore 安装指南：https://dortania.github.io/OpenCore-Install-Guide/
- NullMoth 驱动：https://github.com/nullmoth/nvidia-macos-driver
- NullMoth 3.1：https://github.com/nullmoth/nvidia-macos-driver/releases/tag/v3.1
- 1401：https://github.com/nullmoth/1401
- WTLWireless 0.15.5：https://github.com/watchthelight-labs/WTLWireless/releases/tag/0.15.5
- 本项目记录：`PROJECT-LOG.md`、`SOURCES.md`