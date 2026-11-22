# 回退手册（Windows 侧）

## 原则

- 先备份当前状态，再恢复旧状态；不要直接覆盖唯一可启动的 EFI。
- 不要格式化磁盘、不要清空 NVRAM、不要改 Windows 时区/时间服务。
- 不要用“重装 macOS”作为第一反应。

## 1. 整包回退 EFI

保留一份已知可启动的 EFI 备份（例如 `EFI-working-日期.zip`）：

1. 在 Windows 中把 U 盘 ESP 挂载为盘符（或用 Disk Management/`mountvol`）。
2. 先复制当前 `EFI/` 到本地作为失败现场。
3. 用备份中的 `EFI/` 覆盖 U 盘 `EFI/`。
4. 从 U 盘启动，确认 OpenCore 菜单。

公开仓库的 EFI 是脱敏模板，不是你的个人备份；不要把仓库里的 config 直接覆盖你的工作配置。

## 2. 只回退 config

如果只是改了 SMBIOS/启动项：

1. 备份当前 `EFI/OC/config.plist`。
2. 用之前的 `config.plist` 覆盖。
3. 重新用同版本 `ocvalidate` 校验。
4. 启动并检查序列号/启动项。

## 3. 关闭某个功能

在 `Kernel/Add` 把对应条目的 `Enabled` 改为 `false`：

| 功能 | 条目 |
|---|---|
| 蓝牙 | `BlueToolFixup.kext`、`LegionBtFix.kext`、`WTLWireless...WTLWirelessBt.kext` |
| Wi-Fi | `WTLWireless.kext` |
| 亮度键 | `BrightnessKeys.kext` |
| TSC 同步 | `ForgedInvariant.kext`（仅在确认它是问题来源时） |

一次只关一项，重启验证。

## 4. 显示异常

- 删除 `/Library/NullMoth/edid-override/` 下的 override（先备份）。
- 检查 `nullmoth-backlight` NVRAM 是否为 0；可按 `TROUBLESHOOTING.md` 删除该键。
- 若掉 640×480，优先恢复 60 Hz/默认 EDID，不要在低分辨率状态继续改 EDID。

## 5. NVIDIA 驱动

公开 EFI 不包含 1401/NullMoth 二进制。驱动安装在 macOS `/Library`，不是 EFI：

- 用 1401 App 的卸载/恢复入口，或按上游卸载脚本处理。
- 只恢复 EFI 不会卸载系统卷里的 NVIDIA 驱动；两者要分开回退。
- 若 EFI 排除了 `IONDRVSupport`，移除 NVIDIA 驱动前先恢复对应设置，避免启动黑屏。

## 6. 无法启动时

1. 保留 U 盘和当前 EFI，不要格式化。
2. 尝试 OpenCore 菜单的安全模式/无 NVIDIA 启动入口（如果存在）。
3. 用 Windows 侧备份整包回退。
4. 记录最后一份 OpenCore/panic 日志，再决定下一步。