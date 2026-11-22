# Apple ID / iServices 边界

黑苹果上的 Apple ID、iMessage、FaceTime、iCloud 等服务**不受 Apple 支持**，也不保证可用。以下只是排障顺序，不是绕过 Apple 安全机制的教程。

## 先确认身份

公开 config 的 SMBIOS 是空的；按 `SMBIOS.md` 生成自己的：

- `MacBookPro16,2`
- 有效格式的 12 位序列号
- 与序列号同批生成的 17 位 MLB
- 新的 UUID
- ROM = en0（内建有线网）的真实 MAC

在 macOS 中确认：

```bash
system_profiler SPHardwareDataType
ifconfig en0 | grep ether
networksetup -listallhardwareports
```

如果 `SPHardwareDataType` 仍显示旧序列号，先确认启动的是当前 U 盘 EFI，而不是内置分区上的旧配置。

## 再检查环境

- 系统日期/时间是否自动同步
- 是否能正常访问 Apple 服务（DNS、代理、防火墙、网络）
- Apple ID 是否开启双重认证，是否能收到验证码
- en0 是否为内建以太网，而不是 USB 网卡或 Wi-Fi
- 是否在同一台机器上反复更换身份；频繁更换可能让服务端进入冷却/风控

## 不要做

- 不要使用别人的序列号/MLB/ROM。
- 不要为登录 Apple ID 关闭 Gatekeeper、清空 NVRAM 或重装系统。
- 不要改 Windows 的时区/时间服务来“修” macOS 时间。
- 不要反复生成新序列号；先记录登录失败的完整文本/代码。

## 生成身份后仍失败

记录：

1. 具体错误文字/代码；
2. `system_profiler SPHardwareDataType` 的机型和序列号（公开求助时先脱敏）；
3. `ifconfig en0` 的 MAC 是否与 ROM 一致；
4. 网络和日期时间状态；
5. 是否从“系统设置 → Apple ID”登录，而不是首次设置向导。

如果错误指向账户/双重认证，需要按 Apple 账户流程处理；本项目无法也不应绕过。