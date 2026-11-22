# Wi-Fi / 蓝牙：MT7925

## 当前状态

- Wi-Fi：`WTLWireless.kext` 0.15.0 核心已加载；在测试机上表现为以太网接口，通过 `mtkwifi` 命令行连接。
- 原生 Wi-Fi 菜单：测试机 macOS 25G342 不在 `WTLWirelessNative` 的构建白名单内，插件不会激活，因此没有 Wi-Fi 图标。
- 蓝牙：`BlueToolFixup`、`LegionBtFix`、`WTLWirelessBt` 三个条目在公开 config 中保持禁用；测试机启用后驱动层显示 ready，但 `bluetoothd` 会崩溃。

## Wi-Fi 命令行

安装/使用上游提供的 `mtkwifi` 工具后：

```bash
sudo mtkwifi scan --wait
sudo mtkwifi join "<SSID>" --open       # 开放网络
sudo mtkwifi join "<SSID>" --ask        # WPA2，按提示输入密码
sudo mtkwifi status
sudo mtkwifi autojoin --wait 30
```

不要把真实 SSID、密码、IP 或 MAC 写进仓库/issue；使用占位符。

## 限制

- 测试版只覆盖 open / WPA2-PSK；不支持 WPA3-SAE、WPA2-PSK-SHA256、802.1X。
- 测试机没有 802.11ax/6 GHz/原生菜单/漫游/睡眠唤醒。
- 原生菜单插件按 macOS build 硬门限；系统升级后可能自动退回以太网形态。
- 不要用 Intel `itlwm`/`AirportItlwm` 驱动 MediaTek MT7925。

## 蓝牙

测试机配置过：

- `BlueToolFixup` 2.7.2
- `LegionBtFix` 0.3.0
- `WTLWirelessBt` 0.15.0
- 两个蓝牙 NVRAM 键（1 字节 + 14 字节零）

结果：`MtkBtState=ready` 但系统 `bluetoothd` 报 `Application Triggered Fault`，附近设备列表反复刷新。`LegionBtFix` 的二进制补丁没有构建门限，测试机 25G342 与它假定的 build 偏移不匹配。公开 EFI 因此把三个条目禁用。

后续：

- 等上游提供支持当前 build 的 `LegionBtFix`；
- 或去掉 `LegionBtFix` 只测试另外两个（已知风险：LE 设备靠近时 bluetoothd 可能崩）；
- 不要把“驱动层 ready”误判为“系统蓝牙可用”。

## 上游

- https://github.com/watchthelight-labs/WTLWireless
- https://github.com/watchthelight-labs/WTLLegionBtFix
- https://github.com/acidanthera/BrcmPatchRAM

WTLWireless 内含 MediaTek 固件，分发时需保留其 `LICENSE`、`NOTICE.md` 和 `LICENSES/`；详见 `THIRD-PARTY-NOTICES.md`。