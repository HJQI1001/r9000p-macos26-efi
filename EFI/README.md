# EFI 目录

这是公开的脱敏模板，不是测试机私有 EFI 的逐字节副本。

- `OC/config.plist` 是**安装安全版**：SMBIOS 四项为占位值，`IONDRVSupport` 不排除，NVIDIA/AMFI 参数不启用，AMFIPass 关闭。按 `../docs/SMBIOS.md` 生成自己的身份。
- `OC/config-after-nvidia.plist` 是 1401 安装 NVIDIA 驱动后的参考；未安装驱动时不要直接使用，否则可能黑屏。
- 驱动只保留 `OpenRuntime.efi` 和 `OpenHfsPlus.efi`；Apple `HfsPlus.efi`/`apfs_aligned.efi` 未分发，APFS 使用 OpenCore jumpstart。
- `OC/Tools` 为空；1401/NullMoth 的恢复工具未分发。NVIDIA 驱动卸载请用 1401 App。
- `Kernel/Add` 中蓝牙三件套为禁用；原因见 `../docs/WIFI-BLUETOOTH.md`。
- 修改后必须用同版本 `ocvalidate` 校验；不要直接把整包覆盖到唯一可启动的 U 盘。
- 不要把 NullMoth/NVRM 等 NVIDIA 系统驱动注入 `OC/Kexts`；它们应安装在 macOS `/Library`。

完整结构：

```text
BOOT/
  BOOTx64.efi
  .contentVisibility
OC/
  OpenCore.efi
  ACPI/          SSDT-EC / PLUG-ALT / USB-Reset / USBX / XOSI
  Drivers/       OpenRuntime.efi / OpenHfsPlus.efi
  Kexts/          18 个 kext 目录
  config.plist    安装安全版（脱敏）
  config-after-nvidia.plist  1401 驱动后的参考
```

第三方许可见 `../THIRD-PARTY-NOTICES.md` 与 `../LICENSES/`。