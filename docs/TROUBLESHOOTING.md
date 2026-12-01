# 排错记录与踩坑

## 1. 黑屏后掉到 640×480：先查 NVRAM 背光

测试机曾出现：

```text
开机黑屏
→ 强制重启后 640×480，只剩两个模式
→ 被误判为 GPU 重置
```

当时保存的 NVRAM 值为：

```text
nullmoth-backlight = 02 00 00
```

NullMoth 3.0/3.1 把它解释为 version 2、logical target 0，映射到硬件约 5%，不是严格电气零；但面板仍可能看起来全黑，并伴随 DPMS/EDID/控制台分辨率异常。测试机删除该键后恢复，因此它是有价值的定向排查项，不能仅凭这个值断言所有黑屏的根因。

先检查 `/Library/NullMoth/backlight.log`、`backlight.level`、背光 daemon 和 DPMS 状态。只有确认该键导致恢复异常时，才定向删除：

```bash
sudo nvram -d 7C436110-AB2A-4BBB-A880-FE41995C9F82:nullmoth-backlight
```

不要永久把该键加入 OpenCore `NVRAM/Delete`，也不要因为黑屏就清空整个 NVRAM 或重装。

## 2. 240 Hz override 不可复现

详见 `DISPLAY-240HZ.md`。同样的 384 字节 override，第一次成功、第二次变 640×480。不要把它当作稳定方案；准备断电/恢复手段。

## 3. 亮度键无效：先确认驱动是否加载

测试机曾改 `VoodooPS2Keyboard` 的 `Custom PS2 Map`，完全无效。原因是键盘走 I2C，`VoodooPS2Controller` 实际没有加载。

官方 HID Usage Tables 1.7 定义 Consumer `0x6F` 为 Brightness Increment、`0x70` 为 Brightness Decrement。测试机曾用以下交换映射：

```bash
hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0xC0000006F,"HIDKeyboardModifierMappingDst":0xC00000070},
  {"HIDKeyboardModifierMappingSrc":0xC00000070,"HIDKeyboardModifierMappingDst":0xC0000006F}]}'
```

它只在固件确实反向发送 usage 时成立，不是通用修正。先用 `hidutil list`、`hidutil property --get "UserKeyMapping"` 和 `hidutil monitor` 抓取 F5/F6 的真实 usage，再决定是否映射；不要修改未加载的 `VoodooPS2Keyboard`。

## 4. 全核启动出现 fq_codel panic

测试机移除 `cpus=1` 后，曾出现：

```text
assertion failed: now >= *pkt_enq_time
classq_fq_codel.c
```

两份panic栈分别在 RTL8125 `outputStart` 和不含 RTL812xLucy 帧的 `ifnet_attach/if_qflush` 路径命中同一断言。因此 RTL812xLucy 参与其中一条路径，但没有被证明是唯一根因。公开 AMD 案例和 TSC 时间戳机制仍指向多核 TSC/单调时间问题；EFI 保留 `ForgedInvariant` 1.5.0、Lilu 在前、全核启动和 `TscSyncTimeout=0`。banner 只能证明初始化，不能证明运行时各核完全对齐；不要同时改网卡、TSO、轮询或时序补丁。

## 5. Wi-Fi 没有原生菜单

按顺序查三处，缺一项都不会生效：

1. `Kernel/Add` 里有没有 `WTLWireless.kext/Contents/PlugIns/WTLWirelessNative.kext`（只放文件不加条目 = 不加载）
2. `boot-args` 里有没有 `mtkfe=native mtknativeif=1`
3. **`boot-args` 有没有真的写进 NVRAM** —— 见下面第 11 节

确认实际匹配：

```bash
ioreg -rc WTLWireless -l -w0 | grep -E 'MtkState|MtkNativeAbi|MtkMacAddr'
```

如果 `MtkState` 显示以太网形态而不是 `W6 pass`，说明 Native 没接管。发行版暂时不能关闭「私人 Wi-Fi 地址」——这项已有解决方案，等上游更新后随正式版切换，见 `WIFI-BLUETOOTH.md`。

不要用 Intel `itlwm`/`AirportItlwm` 驱动 MediaTek。

## 6. 蓝牙开启后界面反复刷新

驱动层 `MtkBtState=ready` 不等于系统蓝牙可用，但**单次** `Application Triggered Fault` 也不等于崩溃循环。

判定方法：

```bash
pgrep -x bluetoothd        # 记下 PID
sleep 60
pgrep -x bluetoothd        # 再记一次
ls -lt /Library/Logs/DiagnosticReports | grep -i bluetoothd | head
```

- PID 不变、报告没有增加 → 单次报告，正常
- PID 变化、报告持续增加 → 崩溃循环，回退三件套

顺序必须是 `BlueToolFixup` → `LegionBtFix` → `WTLWirelessBt`，且都在 `Lilu` 之后。`LegionBtFix` 用 masked byte window，不是固定偏移，不存在"版本错位就崩"的问题。

## 7. Apple ID 登录失败

先分清错误文案：**「无法更新账户」指向账号/网络，「无法验证此 Mac」才指向身份**。

见 `APPLE-ID.md`。三条不要做：

- 不要为了"让 `SystemUUID` 等于 `IOPlatformUUID`"去改配置——后者是 `system-id` 的 SHA-1 派生值，本来就不相等
- 不要反复生成序列号，先记录完整错误原文
- 不要在失败后连续重试，会触发限流

## 8. 改了 `boot-args` 但没生效

现象：OpenCore 日志里出现

```
OCVAR: Setting NVRAM 7C436110-...:boot-args - ignored, exists
```

原因：`boot-args` 已经在 NVRAM 里，而 `NVRAM/Delete` 没有列出它，OpenCore 就不覆盖。

修法：在 `NVRAM/Delete → 7C436110-AB2A-4BBB-A880-FE41995C9F82` 里加上 `boot-args`，让它每次启动先删后写。改完再看日志应该是 `- Success`。

这个坑在早期浪费过好几次启动——所有 boot-args 改动全部空转。

## 9. 日志文件是 256 KB 全 0 / 完全没生成

两个独立原因：

**① `EFI/OC/Logs/` 目录不存在**

OpenCore 只往这个目录写文件，目录不存在时**静默放弃**，不报错。先建目录。

**② `Target` 设置不对**

- `Target=3`：写文件 + 屏幕
- `Target=67`：写文件 + 屏幕 + 串口
- `Target=0`：不写文件

`config-logging.plist` 用 `Target=67`。如果生成的文件全是 0，先确认目录存在，再确认 `AppleDebug=true`。

## 10. ACPI 加载失败：`processor 0 already booted` panic

现象：内核 panic，栈顶是 `AppleACPICPU::start`。

原因：`SSDT-PLUG-ALT` 定义了 32 个 `Processor`（`_UID` 0–31），而本机 DSDT 的 `\_SB.PLTF` 下已经有 32 个 `ACPI0007`（`_UID` 也是 0–31），CPU0 被注册两次。

处理：禁用 `SSDT-PLUG-ALT`。如果 BIOS 本身已经定义了处理器对象，这张表就不需要。

相关：`ACPI/Patch` 的 `TableSignature` 如果留空，`_OSI → XOSI` 有可能改到 `SSDT-XOSI` 自己，造成递归。**必须限定 `DSDT`。**

## 11. `built-in` 写了 `01` 但运行时是 `00`

`DeviceProperties` 里的 `built-in=01` 会被网卡驱动在 `start` 时覆盖。`RTL812xLucy` 和 `WTLWireless` 都会。

```bash
ioreg -rw0 -c IOPCIDevice -l | grep -B 30 -A 5 '"built-in"'
```

要修只能改驱动（WTLWireless 开源可改；有线驱动闭源需二进制补丁）。这会影响 iMessage/FaceTime 的内建 en0 判定，见 `APPLE-ID.md`。

## 12. 启动菜单里看不到 Recovery / 安装项

`Misc/Boot/HideAuxiliary=true` 会把 Recovery 类条目隐藏。改成 `false`，或在菜单里按一次空格。

另外 `Misc/Boot/Timeout` 不是 0 时会在倒计时后自动启动第一项；要手动选就设 0。

## 13. 重启/唤醒异常

- 测试机睡眠未完成，当前关闭睡眠。
- 不要添加 `AMDRyzenCPUPowerManagement`/`SMCAMDProcessor`，不要启用 `nvrtd3`、`DynamicPowerManagement=2` 或 `BOOST=0`；这些不是当前证据支持的低风险优化。
- 不应用 GPRW/UPRW/LANC/RTD3 补丁，不改 `SSDT-USB-Reset`/`SSDT-USBX`，不加通用 `SSDT-BATC`。本机电池路径是 `\_SB.PCI0.LPC0.EC0.BAT0`。
- 当前 DSDT 没有重新绑定到运行中的 BIOS/表集合；`UTBDefault.kext` 也不是完整机器 USB map。
- 热重启后可能出现 CPU/IPI 超时或 USB 设备掉枚举；测试时优先完整关机再开机。
- 不要把“热重启失败”直接归因到某一个 kext；先用冷启动复现。

## 14. 摄像头/麦克风没有权限提示

`amfi=0x80` 不是 TCC 修复手段。先确认 USB 摄像头/麦克风枚举，再检查应用的 `NSCameraUsageDescription`/`NSMicrophoneUsageDescription`、camera/audio-input entitlement，以及“系统设置 → 隐私与安全性”中的应用开关。不要读取 TCC.db，也不要把 `tccutil reset` 当常规排错。

```bash
system_profiler SPCameraDataType
system_profiler SPAudioDataType
ioreg -r -c IOUSBHostDevice -l | grep -E 'idVendor|idProduct|USB Product Name'
swift -e 'import AVFoundation; print("camera:", AVCaptureDevice.authorizationStatus(for: .video)); print("microphone:", AVCaptureDevice.authorizationStatus(for: .audio))'
```

## 15. 启动前自检清单

- BIOS 是否仍在 Discrete？
- 启动的 EFI 是否是当前 U 盘那份？
- `ocvalidate` 是否通过？
- SMBIOS 是否为自己的有效身份？
- 是否在同时改显卡驱动、Wi-Fi、蓝牙、240 Hz？
- 是否有可回退的 EFI 备份？

## 来源

- NullMoth 驱动与显示/唤醒 issue：https://github.com/nullmoth/nvidia-macos-driver
- ForgedInvariant（TSC 同步）：https://github.com/ChefKissInc/ForgedInvariant
- WTLWireless / LegionBtFix：https://github.com/watchthelight-labs/WTLWireless
- OpenCore 配置与排错：https://dortania.github.io/OpenCore-Install-Guide/
- HID Usage Tables 1.7：https://usb.org/sites/default/files/hut1_7.pdf
- Apple HID key mapping：https://developer.apple.com/library/archive/technotes/tn2450/_index.html
- Apple 摄像头/麦克风权限：https://support.apple.com/guide/mac-help/control-access-to-your-camera-mchlf6d108da/26/mac/26