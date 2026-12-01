# 硬件与 BIOS

## 机器

| 项目 | 值 |
|---|---|
| 机型 | Lenovo Legion R9000P ADR10（板号 83LV） |
| CPU | AMD Ryzen 9 8945HX，16 核 32 线程，Zen 4 |
| 独显 | NVIDIA RTX 5060 Laptop，8 GB，`10de:2d59`，REV_A1 |
| 核显 | AMD Radeon 610M，`1002:164e`，REV_D8 |
| 内存 | 32 GB |
| SSD | UMIS NVMe 1 TB（保留原分区，安装 macOS 到独立 APFS 空间） |
| 内屏 | BOE NE160QDM-NZB，2560×1600，eDP，240 Hz 面板能力 |
| 有线 | Realtek RTL8125，`10ec:8125`，REV_05 |
| 无线 | MediaTek MT7925，`14c3:7925` |
| 蓝牙 | MT7925 USB 半区，`0489:e111` |
| 音频 | ALC287 `10ec:0287`；2× Awinic AW88399，I2C `0x34/0x35`，ACPI HID `AWDZ8399` |
| 触控板 | I2C HID `FTCS0038` / `PNP0C50`，I2CA `0x38` |
| 摄像头 | UVC（VendorID 5967 / ProductID 9327） |

## BIOS

测试机 BIOS：`RLCN29WW`，2025-08-14。

与 macOS 显示相关的最低设置：

- **共享显存（UMA Frame Buffer）：保持默认 512M**。调到 4G 会挤占 4GB 以下的 PCI 地址空间，独显 BAR 可能分配不出来，表现为卡在 `IOPCIFamily` 初始化
- CSM：关闭
- Secure Boot：关闭（配合 OpenCore `SecureBootModel=Disabled`）
- 内屏要由 RTX 5060 驱动时：显卡模式设为 **Discrete / 独显直连**
- 不要在 Hybrid 模式下把 macOS 设成唯一启动项：当前 OpenCore 排除了 `IONDRVSupport`，Hybrid 下可能黑屏
- **本机 BIOS 没有 "Above 4G Decoding" 选项**，不要去找。有些教程要求开这一项，但这台机器不存在该开关
- 显卡的 Resizable BAR 保持关闭；OpenCore 侧 `ResizeGpuBars=-1`、`ResizeAppleGpuBars=0`

不同 BIOS 版本的选项名称可能不同；不要把其他机型/版本的完整 BIOS 配置直接套用。

## 显示

- 内屏物理由 NVIDIA 独占输出（Discrete 模式）：Windows 下 DxDiag 显示 `DisplayPort Embedded`。
- macOS 基础 EDID 只有 60 Hz；240 Hz 时序位于 Windows 读取到的 DisplayID 扩展块，详见 `DISPLAY-240HZ.md`。
- 默认公开 EFI 不包含任何 EDID override；如果要做 override，先读该文档的风险说明。

## 音频

ALC287 的 codec 相同不代表功放拓扑相同。本机的两个 AW88399 与 Intel Y9000P 参考机的接线/固件不能直接互换；详见 `AUDIO.md`。

## 已知硬件限制

- 610M 在 macOS 没有原生驱动；内屏需要走 NVIDIA 或混合输出实验路径。
- 摄像头/麦克风 TCC 与 AMFI 是不同机制；`amfi=0x80` 不是权限修复。若未弹窗，先检查 USB 枚举、应用 usage keys/entitlements 和系统隐私开关。
- 睡眠/唤醒未完成验收，当前保持关闭。