# 公开 EFI 校验记录

公开版本生成日期：2026-11-22。

## 两份 config

### `EFI/OC/config.plist`（安装安全版，默认使用）

- SHA-256：`78897ce12f2f90e03c989196cdf78698a62877ccc231ebc570770253905b53f0`
- boot-args：`-vi2c-force-polling revpatch=sbvmm,cpuname slide=98`
- `Kernel/Block`：空（安装器/首次启动使用固件帧缓冲）
- `AMFIPass.kext`：禁用
- `Misc/Boot/Timeout`：5
- SMBIOS：全部占位值（12 位序列号 0、17 位 MLB 0、全零 UUID、6 字节零 ROM）
- 机型：`MacBookPro16,2`
- UEFI Drivers：`OpenRuntime.efi` + `OpenHfsPlus.efi`
- APFS：`EnableJumpstart=true`；不含 `apfs_aligned.efi`
- `Misc/Tools`：空；不含 `NullMothSafe.efi`
- `Kernel/Add`：23 条记录

### `EFI/OC/config-after-nvidia.plist`（1401 驱动后参考）

- SHA-256：`c965e6d8e0d3773b3b82b5c991439decfbd971eac3e09eebe010847dda16b2db`
- boot-args：`-vi2c-force-polling revpatch=sbvmm,cpuname slide=98 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0`
- `Kernel/Block`：排除 `IONDRVSupport`
- `AMFIPass.kext`：启用
- `Misc/Boot/Timeout`：1
- SMBIOS：占位值（与安装版相同）
- 仅作为 1401 安装驱动后的参考，**不要在未安装驱动时直接使用**

## ocvalidate

两份 config 均使用 OpenCore 1.0.9 的同源 `ocvalidate`：

```text
No issues found
```

## 公开版与测试机私有版的差异

- 默认 config 是安装安全版，不排除 `IONDRVSupport`、不带 NVIDIA/AMFI 参数；1401 安装驱动后再推进到驱动后状态。
- 移除 Apple `HfsPlus.efi`、`apfs_aligned.efi`。
- 移除 `NullMothSafe.efi` 和 1401 恢复工具条目。
- SMBIOS/旧 config 备份/日志不公开。
- 公开版未在硬件上逐字节复测；测试机私有配置是行为来源。首次使用请先验证 60 Hz、有线网络和最小外设。

## 敏感信息检查

已扫描文本、二进制、Git 历史和提交作者：

- 未发现测试机的序列号、MLB、UUID、ROM、有线/无线/蓝牙 MAC、IP、SSID、账户/主机名、邮箱或 Windows 用户路径。
- 命中项仅为 OpenCore/Apple 标准 NVRAM GUID、上游 kext UUID/编译路径、OpenCore 版本字符串和上游地址常量；不是个人数据。
- 提交作者为 `HJQI1001 <HJQI1001@users.noreply.github.com>`，没有暴露私人邮箱。

## 使用前

1. 生成自己的 SMBIOS（`docs/SMBIOS.md`）。
2. 用同版本 `ocvalidate` 再校验。
3. 保留可启动备份。
4. 不要在唯一可启动 U 盘上直接覆盖。