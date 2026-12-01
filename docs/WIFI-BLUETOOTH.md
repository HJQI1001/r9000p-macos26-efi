# Wi-Fi / 蓝牙：MT7925

状态（2026-12-01）：**Wi-Fi 原生菜单可用、蓝牙可用**。两项都在测试机上跑通并有采集数据。

## 一、当前状态

| 项 | 结果 |
|---|---|
| Wi-Fi 原生菜单 | ✅ 出现在系统设置，不再是"以太网"占位 |
| 驱动版本 | **官方 0.15.5 发行版** |
| 私人 Wi-Fi 地址 | ⚠️ **已有解决方案，待上游更新**（当前发行版用随机 MAC） |
| 连接 | ✅ iPhone 热点、普通 5 GHz 网络均通，HTTP 200 |
| 蓝牙 | ✅ **原生菜单可用**；冷/热启动 `MtkBtState=ready`，A2DP 出声 |
| 蓝牙崩溃循环 | ✅ 未出现（0 份新增 `.ips`） |
| WPA3 / 802.1X / 漫游 / 隐藏 SSID / AWDL | ❌ 驱动未实现，见第五节 |

## 二、Wi-Fi：仓库用官方 0.15.5 发行版

### 版本选择

仓库内是 **WTLWireless 0.15.5 官方发行版**（`watchthelight-labs/WTLWireless` release 0.15.5），不是自建构建。

选择发行版而不是测试版的原因：

- 发行版经过上游签名与发布流程，可直接校验 `SHA256SUMS.txt`
- 功能与测试版一致：原生菜单、关联、DHCP 全部正常
- **唯一差异：发行版暂时不能关闭「私人 Wi-Fi 地址」**，只能用系统生成的随机 MAC。这项已有解决方案，待上游更新

### 私人 Wi-Fi 地址（Private Wi-Fi Address）

macOS 默认对每个网络使用随机 MAC。关闭这个选项才能写回网卡出厂地址。

| 版本 | 能否关闭私人地址 | 说明 |
|---|---|---|
| **官方 0.15.5 发行版**（仓库内） | ❌ | 写 MAC 的补丁尚未合并进发行版 |
| 自建测试版（fork + PR #15） | ✅ 实测可用 | 基于 `tahoe-wcl-ready-25g422` 分支，`ABI=25G332 NO_LINKCHECK=1` 构建 |

**当前策略：先用发行版，接受随机 MAC；解决方案已存在，等上游更新后随正式版切换。**

随机 MAC 的实际影响很小：日常上网、DHCP、漫游都不受影响；只有需要 MAC 绑定（公司网络准入、路由器白名单）时才需要硬件地址。

如果想自己构建测试版：

```bash
git clone --branch tahoe-wcl-ready-25g422 https://github.com/Yangcheng811/WTLWireless.git
cd WTLWireless
ABI=25G332 NO_LINKCHECK=1 ./build.sh
codesign --force --deep --sign - out/WTLWireless.kext
```

`ABI=25G332` 让构建产物按 25G332 的 ABI 行生成，用于匹配 25G342 的内核布局。自建构建是 ad-hoc 签名，升级系统或重建缓存后需要重新部署。

### 实测指纹（脱敏）

```
MtkNativeAbiBuild = 25G332
MtkState          = W6 pass: en1 passing traffic
Hardware Port     = Wi-Fi / en2
HTTP              = 200 (87–106 ms)
```

发行版实测：iPhone 个人热点、普通 5 GHz 网络均能关联、DHCP、HTTP 200。

自建测试版在同样场景下额外验证了「关闭私人地址 → 使用出厂 MAC」这条路径。

### 必需的三个条件

缺一不可：

1. `Kernel/Add` 里有 `WTLWireless.kext`
2. `Kernel/Add` 里有 `WTLWireless.kext/Contents/PlugIns/WTLWirelessNative.kext`，`MinKernel 25.0.0` / `MaxKernel 25.99.99`
3. `boot-args` 含 `mtkfe=native mtknativeif=1`

只放文件不加条目，插件不会加载，界面仍是以太网。

### 已知限制

- 官方 0.15.5 的 Native 白名单是 `25G241 / 25G332 / 25G416`，**不含 25G342**。测试机（25G342）实测发行版工作正常；如果 Native 未加载，用 `mtkfe=native` 与 `ioreg -rc WTLWireless` 确认实际匹配到哪一行。
- `networksetup -getairportnetwork` 可能报"未关联"，这是工具与驱动的兼容问题，以 `MtkState` 与 `ifconfig` 为准。

## 三、蓝牙：三条目全部启用

### 加载顺序

```
Lilu.kext
WTLWireless.kext
WTLWireless.kext/Contents/PlugIns/WTLWirelessNative.kext   MinKernel 25.0.0  MaxKernel 25.99.99
BlueToolFixup.kext
LegionBtFix.kext
WTLWireless.kext/Contents/PlugIns/WTLWirelessBt.kext       MinKernel 21.0.0
```

`LegionBtFix` 必须在 `Lilu` 和 `BlueToolFixup` 之后。

### 冷启动 vs 热启动（实测）

| 项 | 热启动 | 冷启动 |
|---|---|---|
| `MtkBtSectionsSent` | 1 | **3** |
| `MtkBtSectionsSkipped` | 2 | **0** |
| `MtkBtBlocksSent` | 166 | **1792** |
| `MtkBtBytesSent` | 41,472 | **447,872** |
| `MtkBtElapsedMs` | 1386 | **2699** |
| 丢包 | 0 | 0 |
| 新增 `.ips` | 0 | 0 |

冷启动是完整三段重传，热启动只补第三段——这是固件缓存机制的正常表现，不是缺陷。

冷启动完整记录：

```
chip 7925 fw_ver 00004200 flavor 0;
section 0: 74176 bytes in 297 blocks;
section 1: 332224 bytes in 1329 blocks;
section 2: 41472 bytes in 166 blocks;
ready in 2699 ms, 0 interrupt packets dropped;
```

### 关于 `bluetoothd` 单次报告

早期版本曾出现 `Application Triggered Fault` 报告。判定方法：比较一分钟前后的 `bluetoothd` PID。

- PID 稳定、蓝牙可用 → 单次报告，不是崩溃循环
- PID 变化、报告持续增加 → 崩溃循环，回退

`LegionBtFix` 0.3.0 不是固定文件偏移，而是两组 masked byte window：

- LE own-address：43 字节窗口，偏移 20 替换为 `b1 01 90`
- BT clock：51 字节窗口，偏移 39 替换为 `eb`

所以"版本不匹配导致偏移错位"这个担心不成立——窗口扫描会自己找位置。

## 四、两个蓝牙 NVRAM 变量

`config` 的 `NVRAM/Add` 里有：

```
bluetoothExternalDongleFailed      = 00
bluetoothInternalControllerInfo    = 0000000000000000000000000000
```

长度正确，不需要改。`NVRAM/Delete` 里也列了这两项，保证每次启动先删后写。

## 五、能力边界（六项）

驱动二进制关键字统计：

| 关键字 | 命中 | 含义 |
|---|---|---|
| `dragonfly` | 0 | 无 SAE 握手 |
| `8021x` | 0 | 无企业级认证 |
| `awdl` | 0 | 无 AWDL 接口 |
| `roam` | 0 | 无漫游逻辑 |
| `bss_transition` | 0 | 无 802.11k/v/r |
| `eapol` | 1 | 自建 4 次握手机器 |

| 能力 | 为什么不行 | 绕法 |
|---|---|---|
| **WPA3-SAE** | 只实现 WPA2 的 4 次握手（HMAC-SHA1），无 SAE/Dragonfly（ECC P-256 + hash-to-curve） | 路由器开 WPA2/WPA3 混合模式 |
| **WPA2-SHA256 / MFP** | 只实现 AKM 2，无 802.11w 的 BIP/加密管理帧 | 用纯 WPA2-PSK |
| **802.1X 企业级** | 驱动自建 4 次握手，没把 EAP 上层接给系统 | 无 |
| **同网漫游** | 无 802.11k/v/r，表现为咬着弱信号 AP 直到断开 | 无 |
| **AWDL / AirDrop / 隔空播放 / 随航** | 当前发行版不创建 `awdl0` 虚拟接口 | **已有解决方案，待上游更新**；fork 已跑通（仅 25G332 头），上游列为 phase C |
| **隐藏 SSID** | 扫描为被动收集，无定向 probe request | 把 SSID 广播出来 |

## 六、只读采集命令

```bash
# Wi-Fi 状态
ioreg -rc WTLWireless -l -w0 | grep -E 'MtkState|MtkMacAddr|MtkNativeAbi'
networksetup -listallhardwareports

# 蓝牙状态
ioreg -rc WTLWirelessBt -l -w0 | grep MtkBt
pgrep -x bluetoothd
ls -lt /Library/Logs/DiagnosticReports | grep -i bluetoothd | head

# kext 加载
kmutil showloaded --list-only | grep -Ei 'Lilu|BlueToolFixup|LegionBtFix|WTLWireless'
```

采集结果上传前必须脱敏：去掉真实 MAC、SSID、IP。

## 七、许可与上游

- WTLWireless：分发时保留 `LICENSE`、`NOTICE.md` 和 `LICENSES/`；MediaTek 固件只限搭配 MediaTek 设备使用
- BlueToolFixup / LegionBtFix：GPL-2.0，再分发需对应源码与许可

上游：

- https://github.com/watchthelight-labs/WTLWireless
- https://github.com/watchthelight-labs/WTLWireless/releases/tag/0.15.5
- https://github.com/watchthelight-labs/WTLLegionBtFix
- https://github.com/Yangcheng811/WTLWireless （`tahoe-wcl-ready-25g422` 分支）
- https://github.com/acidanthera/BrcmPatchRAM
