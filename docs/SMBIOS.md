# 生成你自己的 SMBIOS

公开 `EFI/OC/config.plist` 里的四项是占位值：

- `SystemProductName`: `MacBookPro16,2`
- `SystemSerialNumber`: 12 个 `0`
- `MLB`: 17 个 `0`
- `SystemUUID`: 全零 UUID
- `ROM`: 6 个零字节

这不会得到可用的 Apple 服务，也不应直接拿来长期启动。请在本地生成自己的身份，不要使用本仓库作者或任何其他人的序列号。

## 1. 生成序列号和 MLB

使用 OpenCore 自带的 `macserial`（GenSMBIOS 也是它的包装）：

```bash
./macserial --model MacBookPro16,2 --num 1
```

输出形如：

```text
<SERIAL> | <MLB>
```

检查：

```bash
./macserial --verify <MLB>
./macserial --info <SERIAL>
```

`--verify` 应报告 MLB 校验和有效；`--info` 应显示 `MacBookPro16,2`。macserial 只表示格式/校验和“可能有效”，不保证 Apple 服务器接受，也不保证 iServices 可用。

## 2. UUID

```bash
uuidgen
```

使用大写或小写均可；写入 `SystemUUID`。

## 3. ROM = en0 的真实 MAC

在 macOS 中：

```bash
networksetup -listallhardwareports
ifconfig en0 | awk '/ether/{print $2}'
```

把 en0 的 6 字节 MAC 写入 `PlatformInfo/Generic/ROM`（Data 类型），不要使用随机 `02:...` 地址，也不要用 Wi-Fi 的 MAC 代替有线 en0。

前提是 en0 是内建有线网。若 en0 是 USB 网卡/Wi-Fi，先修正网络接口顺序，再生成身份。

## 4. 写入 config

只改 `PlatformInfo/Generic` 的这四项，不要改 `SystemProductName`、AMD patches、boot-args 或其他 kext。

修改后：

```bash
./ocvalidate EFI/OC/config.plist
```

应无错误。然后在 macOS 重启后验证：

```bash
system_profiler SPHardwareDataType
ifconfig en0 | grep ether
```

## 5. Apple 服务

序列号/MLB/UUID/ROM 是必要条件，不是充分条件。Apple ID 还可能受网络、日期时间、双重认证、账户状态和服务端策略影响。详见 `APPLE-ID.md`。

## 安全

不要提交自己的 `config.plist`、SMBIOS、MAC、Apple ID 或原始日志到公开仓库；不要使用别人的身份。生成的身份只在本机保存。

## 来源

- macserial（OpenCorePkg 工具）：https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/macserial
- GenSMBIOS（macserial 的交互包装）：https://github.com/corpnewt/GenSMBIOS
- Apple ID 边界：见 `APPLE-ID.md`。