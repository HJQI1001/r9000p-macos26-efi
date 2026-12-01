# Apple ID / iServices 边界与实测记录

黑苹果上的 Apple ID、iMessage、FaceTime、iCloud 等服务**不受 Apple 支持**，也不保证可用。本文记录测试机上的一次完整排查过程，目的是说明"卡在哪一层"，不是绕过 Apple 安全机制的教程。

## 结论先行

测试机（macOS 26.7.3 / 25G342）的状态是：

> **认证能走通（密码 + 双重认证都通过），但令牌没有落地、本地账户记录没有创建。**
> 界面停在服务条款，或报「无法更新账户 / 发生未知错误」。

已排除账号侧（换用另一个网页可正常登录的账号，同样失败），指向**设备身份层**。

## 身份配置

公开 config 的 SMBIOS 是空的；按 `SMBIOS.md` 生成自己的：

| 项 | 生成规则 | 测试机实际（脱敏） |
|---|---|---|
| `SystemProductName` | `MacBookPro16,2` | 同 |
| `SystemSerialNumber` | 12 位、格式合法、未被占用 | `••••••••••••` |
| `MLB` | 与序列号同批生成的 17 位 | `•••••••••••••••••` |
| `SystemUUID` | 任意新 UUID | `••••••••-••••-••••-••••-••••••••••••` |
| `ROM` | **等于 en0 的真实 MAC** | 与 en0 一致 ✅ |
| `SecureBootModel` | iServices 通常要求 `Default` | **`Disabled`** ⚠️ |

```bash
system_profiler SPHardwareDataType
ifconfig en0 | grep ether
nvram -p | grep '^ROM'
```

`ROM` 与 en0 MAC 一致是硬性要求；`SystemUUID` **不需要**等于 `IOPlatformUUID`（后者是 `system-id` 的 SHA-1 派生值，两者本来就不相等）。

## 本次实测：走到哪一步

| 阶段 | 结果 |
|---|---|
| 输入账号密码 | ✅ 通过 |
| 双重认证验证码 | ✅ 通过 |
| 服务条款页 | ⚠️ 点「同意」两次不前进 |
| 创建本地账户记录 | ❌ 零写入 |
| 最终提示 | 「无法更新账户 / 发生未知错误」 |

关键观测：

**① 账户库全程零变化**

登录尝试期间对 `ZACCOUNT` 表与钥匙串 `com.apple.account` 条目做了 72 次采样：

```
22:26:48  n=3  users=[local,-,local]  key=0  accd=505
22:32:00  n=3  users=[local,-,local]  key=0  accd=505
```

`n` = `ZACCOUNT` 行数，`key` = 钥匙串条目数。整个流程（含认证通过、卡在条款）**没有写入任何一条账户记录**。

**② 换账号同样失败**

用一个确认能在网页端正常登录的账号重试，结果从「无法更新账户」变成「验证失败 / 发生未知错误」。说明请求在**设备身份校验**阶段被拒，不是凭据错误。

**③ 卡在条款 ≠ 账号问题**

密码与 2FA 都过了，流程推进到条款确认；条款提交后服务端未返回可用令牌，客户端无法继续创建账户。

**④ 系统日志整体关闭（排障障碍）**

```
log show --last 2m  →  0 行
logd 运行中，但不采集任何记录
```

拿不到 `akd` 的错误码、TLS 细节和 HTTP 状态，只能靠账户库与界面行为反推。**如果要深入排查，先解决日志采集。**

## 五个假设与验证顺序

按"风险从低到高"排列，一步一变量。

### 假设 A：账号侧还有待接受的条款（最省事）

手机浏览器 → `appleid.apple.com` → 登录 → 检查待接受条款 / 隐私政策更新 → 全部接受 → 回 Mac 重试。

依据：第一次尝试卡在条款页；若账号侧有未处理条款，客户端拿不到令牌。

### 假设 B：`SecureBootModel=Disabled` 导致设备证明失败

```
Misc → Security → SecureBootModel: Disabled → Default
```

依据：iServices 相关流程通常要求 `Default`。风险低，代价是一次重启。

> 公开的三份 config 目前都是 `Disabled`（沿用测试机现状）。改成 `Default` 需要自己验证启动是否受影响。

### 假设 C：T2 机型要求安全隔区（最难）

`MacBookPro16,2` 是 **T2 机型**，真机靠 Secure Enclave 做设备证明。黑苹果没有 SE，某些流程可能无法完成。

换无 T2 机型（如 `MacBookPro14,3`、`iMac19,1`）可绕过这一层，但会影响电源管理、GPU 输出、显示时序，**必须备份 config 并准备回滚**。

### 假设 D：en0 不是"内建"网卡

iMessage / FaceTime 明确要求内建 en0，iCloud 部分流程也会校验。

测试机实测：`DeviceProperties` 写了 `built-in=01`，但运行时 `ioreg` 读到的**全部是 `<00>`** —— `RTL812xLucy` 与 `WTLWireless` 在 `start` 时把属性覆盖回去了。

```bash
ioreg -rw0 -c IOPCIDevice -l | grep -B 30 -A 5 '"built-in"'
```

修复方向（优先级最低，需改驱动）：

- `WTLWireless` 开源，可改掉覆盖 `built-in` 的代码后重编
- 有线网卡驱动闭源，需二进制补丁，风险高

### 假设 E：陈旧账户库残留

清除 `idms` + `AppleIDAuthentication` 脏记录并重启 `accountsd`。测试机实测：清理后重试仍失败且 0 写入，**这条已排除**。

## 建议顺序

```
1. App Store 单独试登录（零风险分流：能登说明认证没问题，问题在 iServices）
2. 浏览器处理账号条款（假设 A）
3. SecureBootModel → Default，重启重试（假设 B）
4. 换无 T2 机型 SMBIOS（假设 C，风险中）
5. 改驱动让 built-in=01 生效（假设 D，风险高）
```

## 不要做

- 不要使用别人的序列号 / MLB / ROM
- 不要为登录 Apple ID 关闭 Gatekeeper、清空 NVRAM 或重装系统
- 不要改 Windows 的时区/时间服务来"修" macOS 时间
- 不要反复生成新序列号；先记录完整错误文本
- 不要在失败后连续重试，会触发服务端限流（1–24 小时）
- 不要把 `raw/` 采集里的序列号、UUID、MAC、IP 发到公开地方

## 求助时提供什么

1. 完整错误文字 / 错误码，出现在哪一步（账号后 / 密码后 / 2FA 后 / 条款页）
2. `system_profiler SPHardwareDataType` 的机型（序列号先脱敏）
3. `ifconfig en0` 的 MAC 是否与 `ROM` 一致
4. `built-in` 实际值（`<01>` 还是 `<00>`）
5. `SecureBootModel` 当前值
6. 系统日志是否正常采集（`log show --last 1m | wc -l`）
