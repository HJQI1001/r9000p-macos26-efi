# 排错记录与踩坑

## 1. 黑屏后掉到 640×480：先查 NVRAM 背光

测试机曾出现：

```text
开机黑屏
→ 强制重启后 640×480，只剩两个模式
→ 被误判为 GPU 重置
```

根因是 NVRAM：

```text
nullmoth-backlight = 02 00 00   (亮度等级 0)
```

驱动按 NVRAM 亮度恢复，亮度 0 导致面板 DPMS 关闭，EDID 读不到，驱动退回控制台分辨率。

处理（只删除该键）：

```bash
sudo nvram -d 7C436110-AB2A-4BBB-A880-FE41995C9F82:nullmoth-backlight
```

测试机固件拒绝部分 NVRAM 写入，但删除成功。不要因为黑屏就立即清空整个 NVRAM 或重装。

## 2. 240 Hz override 不可复现

详见 `DISPLAY-240HZ.md`。同样的 384 字节 override，第一次成功、第二次变 640×480。不要把它当作稳定方案；准备断电/恢复手段。

## 3. 亮度键无效：先确认驱动是否加载

测试机曾改 `VoodooPS2Keyboard` 的 `Custom PS2 Map`，完全无效。原因是键盘走 I2C，`VoodooPS2Controller` 实际没有加载。

亮度键发的是 HID Consumer 页 `0x6F/0x70`，测试机用：

```bash
hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0xC0000006F,"HIDKeyboardModifierMappingDst":0xC00000070},
  {"HIDKeyboardModifierMappingSrc":0xC00000070,"HIDKeyboardModifierMappingDst":0xC0000006F}]}'
```

方向只是交换，不代表所有机器都需要；先确认键值/用法页，再改。

## 4. 全核启动出现 fq_codel panic

测试机移除 `cpus=1` 后，曾出现：

```text
assertion failed: now >= *pkt_enq_time
classq_fq_codel.c
```

栈可能在 RTL8125 `outputStart`，也可能只在 `ifnet_attach/if_qflush`。公开 AMD 案例和 TSC 时间戳机制指向 AMD 多核 TSC 不同步；EFI 加入 `ForgedInvariant` 做 TSC 同步。它不是 Apple 官方组件，是否有效要看你自己的硬件/系统版本；先确认 kext 加载，不要同时改多个变量。

## 5. Wi-Fi 没有原生菜单

`WTLWirelessNative` 对 macOS build 有硬门限；测试机 25G342 不在白名单内。核心仍可提供以太网形态接口，用 `mtkwifi` 连接。不要用 Intel 驱动替代 MediaTek。

## 6. 蓝牙开启后界面反复刷新

不是“驱动没加载”那么简单：驱动层可能显示 ready，但 `LegionBtFix` 对 `bluetoothd` 的固定偏移补丁与当前 build 不匹配，导致 `Application Triggered Fault`。公开 EFI 将蓝牙三件套禁用。

## 7. Apple ID 登录失败

先按 `SMBIOS.md` 生成自己的身份，并确认 ROM 等于 en0 MAC；再看 `APPLE-ID.md` 的网络/时间/2FA/账户检查。不要反复生成序列号或清 NVRAM。

## 8. 重启/唤醒异常

- 测试机睡眠未完成，当前关闭睡眠。
- 热重启后可能出现 CPU/IPI 超时或 USB 设备掉枚举；测试时优先完整关机再开机。
- 不要把“热重启失败”直接归因到某一个 kext；先用冷启动复现。

## 9. 启动前自检清单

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