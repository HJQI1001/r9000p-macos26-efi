# 公开前脱敏说明

本仓库从测试机的私有记录/EFI 生成，公开前做了以下处理。本文只列类别，不复述真实值。

## 已移除的个人/设备标识

- SMBIOS：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 全部改为占位值（全零）。
- 有线/无线/蓝牙 MAC 地址、IP 地址、DNS、SSID、路由器地址。
- Apple ID/邮箱/账户名、Windows 用户名/主机名、用户目录路径。
- 磁盘/卷 UUID、恢复分区标识、原始 OpenCore/panic 日志、DxDiag 原文。
- 旧 `config.plist.before-*` 备份（其中含旧 SMBIOS）。
- macOS 恢复镜像、NVIDIA 驱动包/固件、1401 安装器、`system-profile.json`。

## 未公开的二进制/Apple 内容

- 不包含 macOS 安装镜像或 `com.apple.recovery.boot`。
- 不包含 Apple `HfsPlus.efi` 或 `apfs_aligned.efi`（后者为 Apple apfs.efi 构建）。
- 不包含 `NullMothSafe.efi`（来源/再分发许可不明确）。
- 不包含 NullMoth/1401 的驱动/应用二进制；只提供上游链接。
- 不包含个人日志、崩溃报告、EDID override 二进制或原始 Windows 采证。

## 公开 EFI 的功能差异

- 拆成三份 config：`config.plist` 为安装安全版（不排除 `IONDRVSupport`、无 NVIDIA/AMFI 参数、AMFIPass 关闭）；`config-after-nvidia.plist` 为 1401 驱动后的参考；`config-logging.plist` 为驱动后临时日志配置。
- 使用 `OpenHfsPlus.efi` 代替 Apple `HfsPlus.efi`。
- 不再加载 `apfs_aligned.efi`，依赖 OpenCore 的 APFS jumpstart；`UEFI/APFS/EnableJumpstart=true`。
- 删除 `Misc/Tools` 的两个 1401/NullMoth 恢复入口。
- 保留其余 ACPI/kext/AMD patches/启动参数；三份 config 均通过同源 `ocvalidate`。日用配置 `Misc/Debug/Target=0`（不写文件），只有临时日志配置设为 67。
- WTLWireless 使用**官方 0.15.5 发行版**（含 LICENSE/NOTICE），不使用个人自建的 ad-hoc 签名构建；自建测试版仅在文档中描述，不随仓库分发。
- NVIDIA 驱动不在 EFI 中；由 1401 安装到 macOS `/Library`。

这些差异意味着公开 EFI **不是测试机私有 EFI 的逐字节副本**。首次使用应从 60 Hz、有线网络和最小外设开始验证。

## 仍然包含的硬件信息

以下不是个人身份，属于硬件排障所需的公开标识：

- CPU/GPU/网卡/声卡/触控板型号和 PCI/USB ID
- 面板型号与时序（不含 EDID 二进制）
- BIOS 版本、OpenCore/kext 版本

如果你认为某条信息仍应移除，请开 issue 说明具体文件/字段。

## 提交前检查

- 三份 config 的 SMBIOS 四项必须保持占位，直到使用者本地生成。
- 不得提交 `config.plist.before-*`、`*.log`、`*.panic`、SysReport 生成的转储或 `system-profile.json`。
- 不得提交个人 MAC/IP/SSID/序列号/Apple ID。
- 提交前对三份 config 运行 `ocvalidate`，检查 SHA-256 清单，并检查 `git diff --cached`。