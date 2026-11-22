# 启动参数、SIP 与 AMFI

## 两份配置

| 配置 | boot-args | Kernel.Block | AMFIPass | 用途 |
|---|---|---|---|---|
| `config.plist` | `-vi2c-force-polling revpatch=sbvmm,cpuname slide=98` | 空 | 关闭 | 安装 macOS / 首次进桌面 |
| `config-after-nvidia.plist` | `-vi2c-force-polling revpatch=sbvmm,cpuname slide=98 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0` | 排除 `IONDRVSupport` | 开启 | 1401 装完 NVIDIA 驱动后 |

**EFI 不包含 NVIDIA 驱动。** 默认 config 不排除 `IONDRVSupport`，让安装器/首次启动使用固件帧缓冲；1401 安装驱动后会把配置推进到右侧状态。没有驱动时直接使用 `config-after-nvidia.plist` 可能黑屏。

下面是驱动后参考配置的参数说明；它们是特定机型/驱动的实验组合，不应无条件复制到其他机器。

| 参数 | 用途 / 注意 |
|---|---|
| `-vi2c-force-polling` | 本机触控板需要轮询；去掉可能导致触控板失效 |
| `revpatch=sbvmm,cpuname` | RestrictEvents 的更新/CPU 名称处理 |
| `slide=98` | 本机 KASLR slide，不是通用值；换内存映射/驱动后要重新验证 |
| `nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth` | NullMoth NVIDIA 帧缓冲/加速/四头/关闭平滑 |
| `amfi_get_out_of_my_way=0x1 amfi=0x80` | 允许未签名 NVIDIA kext；会削弱 AMFI/TCC 行为 |
| `ipc_control_port_options=0` | 兼容项 |

## SIP / Secure Boot

测试机：

- `csr-active-config = 0x0A43`
- `SecureBootModel = Disabled`
- `DmgLoading = Signed`
- `Vault = Optional`

这些设置服务于未签名/第三方 NVIDIA 驱动，不等同于通用安全建议。不要为了“省事”关闭整机 Gatekeeper 或随意扩大 SIP 放宽范围。

## 日志

测试机公开 config 把 `Misc/Debug/Target` 设为 `0`（减少启动输出）。排错时可临时启用文件日志：

- 只写文件、不显示屏幕：需要 OpenCore 1.0.9 的 Target 值 65（0x41，启用位 + 文件）
- `ApplePanic=true`、`SysReport=true` 可保留
- `-v` 会显示 macOS 屏幕日志；不要把它与“日志写 U 盘”混为一谈
- 排查完恢复原设置；公开仓库不附带个人日志

## 不应添加的参数

- 不要添加 `nv_disable=1` 或 `-wegnoegpu` 来“修显卡”，那会隐藏 NVIDIA。
- 不要把 Intel `CpuTscSync` 直接加到 AMD 机器。
- 不要在未确认情况下改 `ResizeAppleGpuBars`/`ResizeGpuBars`；安装器和已安装系统的要求不同。
- 不要用 `-v debug=0x100` 作为永久日用参数；它会拖慢启动并增加屏幕噪声。

## 参考

- OpenCore 配置文档：https://dortania.github.io/OpenCore-Install-Guide/
- NullMoth 驱动：https://github.com/nullmoth/nvidia-macos-driver
- ForgedInvariant（TSC 同步）：https://github.com/ChefKissInc/ForgedInvariant