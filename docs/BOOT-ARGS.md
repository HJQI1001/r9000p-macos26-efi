# 启动参数、SIP 与 AMFI

## 三份配置

| 配置 | boot-args | Kernel.Block | AMFIPass | 用途 |
|---|---|---|---|---|
| `config.plist` | `-vi2c-force-polling revpatch=sbvmm,cpuname slide=98` | 空 | 关闭 | 安装 macOS / 首次进桌面 |
| `config-after-nvidia.plist` | `-vi2c-force-polling revpatch=sbvmm,cpuname slide=98 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 mtkfe=native mtknativeif=1` | 排除 `IONDRVSupport` | 开启 | 1401 装完 NVIDIA 驱动后 |
| `config-logging.plist` | 与驱动后配置相同 | 排除 `IONDRVSupport` | 开启 | 驱动安装后的临时文件日志；不是日用配置 |

**EFI 不包含 NVIDIA 驱动。** 默认 config 不排除 `IONDRVSupport`，让安装器/首次启动使用固件帧缓冲；1401 安装驱动后会把配置推进到驱动后状态。没有驱动时直接使用 `config-after-nvidia.plist` 或 `config-logging.plist` 可能黑屏。

下面是驱动后参考配置的参数说明；它们是特定机型/驱动的实验组合，不应无条件复制到其他机器。

| 参数 | 用途 / 注意 |
|---|---|
| `-vi2c-force-polling` | 本机触控板需要轮询；去掉可能导致触控板失效 |
| `revpatch=sbvmm,cpuname` | RestrictEvents 的更新/CPU 名称处理 |
| `slide=98` | 本机 KASLR slide，不是通用值；换内存映射/驱动后要重新验证 |
| `nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth` | NullMoth NVIDIA 帧缓冲/加速/四头/关闭平滑 |
| `amfi_get_out_of_my_way=0x1 amfi=0x80` | 允许未签名 NVIDIA kext；会削弱 AMFI。TCC 是独立机制，不能把它当摄像头/麦克风权限修复 |
| `ipc_control_port_options=0` | 兼容项 |
| `mtkfe=native mtknativeif=1` | 让 `WTLWirelessNative` 接管，出现原生 Wi-Fi 菜单。**必须与 `Kernel/Add` 里的 Native 条目配对**，缺一项都不会生效。安装版不启用 |

## SIP / Secure Boot

测试机：

- `csr-active-config = 0x0A43`
- `SecureBootModel = Disabled`
- `DmgLoading = Signed`
- `Vault = Optional`

这些设置服务于未签名/第三方 NVIDIA 驱动，不等同于通用安全建议。不要为了“省事”关闭整机 Gatekeeper 或随意扩大 SIP 放宽范围。

## 启动菜单键盘与日志

日用配置：`PickerMode=Builtin`、`Timeout=1`（1 秒后自动启动第一项）、`HideAuxiliary=false`、`KeySupport=true`、`KeySupportMode=V1`、`PollAppleHotKeys=false`、`TakeoffDelay=0`。

文字菜单 + 1 秒超时是为了无人值守启动；如果需要选择 Recovery 或其它条目，把 `Timeout` 改成 `0` 再操作。键盘失灵时按顺序单变量排查：`KeySupportMode=V1 → V2 → Auto`，或改 `PointerSupport`；不要一次改多项。

日志：`Misc/Debug/Target=0`（不写文件），`AppleDebug=true`、`ApplePanic=true`（panic 文本保留）。需要完整文件日志时换 `config-logging.plist`（`Target=67`），**并确认 `EFI/OC/Logs/` 目录存在**——目录不存在时 OpenCore 会静默放弃写文件。

- 只写文件、不显示屏幕：OpenCore 1.0.9 的 `Target=65`（`0x41`）
- `config-logging.plist` 同时设置 `DisableWatchDog=true`、`AppleDebug=true`、`ApplePanic=true`
- 日志位于 EFI 卷根目录：`opencore-YYYY-MM-DD-HHMMSS.txt`
- 不要使用 `Target=193`（`0xC1`）除非已验证固件 FAT 实现可靠
- `-v` 是 macOS 屏幕日志，不等于 OpenCore 文件日志
- 排查完恢复 `Target=0`；公开仓库不附带个人日志

## 补丁与构建清理

- 仅支持 Darwin 25.6.0 时，旧 Visual `thread_invoke/thread_dispatch` 补丁的 `MaxKernel=25.3.99` 已不适用，候选版将其禁用；当前 Visual Count 3 与 laobamac Count 2 补丁保留。
- `IOPCIIsHotplugPort`、PS2 条目、Shaneee PAT、ACPI 与 kext 依赖顺序均不因“清理”而删除；它们需要分别做硬件对照测试。
- 候选版使用同一份本地 OpenCore 1.0.9 RELEASE 包中的 `BOOTx64.efi`、`OpenCore.efi`、`OpenRuntime.efi` 和 `OpenHfsPlus.efi`，避免 DEBUG/RELEASE 混用。1.0.9 仍是开发快照，不是官方 Releases 页的最新稳定版；不要盲目降级到 1.0.8。

## 不应添加的参数

- 不要添加 `nv_disable=1` 或 `-wegnoegpu` 来“修显卡”，那会隐藏 NVIDIA。
- 不要把 Intel `CpuTscSync` 直接加到 AMD 机器。
- 不要在未确认情况下改 `ResizeAppleGpuBars`/`ResizeGpuBars`；安装器和已安装系统的要求不同。
- 不要用 `-v debug=0x100` 作为永久日用参数；它会拖慢启动并增加屏幕噪声。

## 参考

- OpenCore 配置文档：https://dortania.github.io/OpenCore-Install-Guide/
- OpenCorePkg 发布页：https://github.com/acidanthera/OpenCorePkg/releases
- AMD Vanilla 补丁与 Darwin 版本范围：https://github.com/AMD-OSX/AMD_Vanilla
- NullMoth 驱动：https://github.com/nullmoth/nvidia-macos-driver
- ForgedInvariant（TSC 同步）：https://github.com/ChefKissInc/ForgedInvariant