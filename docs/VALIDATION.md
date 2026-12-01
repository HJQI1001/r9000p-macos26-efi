# 公开 EFI 校验记录

更新日期：2026-12-01。本次包含**静态检查**与**真机验证结果**两部分，真机部分明确标注了验证边界。

## 一、三份 config

### `EFI/OC/config.plist`（安装安全版，默认使用）

```
SHA-256  9d52c04c6d3677eb81e83d2e927ac519cd32191f194794f27fc9a39a4389e672
```

- boot-args：`-vi2c-force-polling revpatch=sbvmm,cpuname slide=98`
- `Kernel/Block`：空（安装器/首次启动使用固件帧缓冲）
- `AMFIPass.kext`：禁用
- WTL 蓝牙三件套（Native / BlueToolFixup / LegionBtFix / WTLWirelessBt）：禁用
- `Kernel/Add`：24 条记录，19 条启用
- `Misc/Debug/Target`：0
- SMBIOS：全部占位（12 位序列号 0、17 位 MLB 0、全零 UUID、6 字节零 ROM）

### `EFI/OC/config-after-nvidia.plist`（驱动装好后的日用）

```
SHA-256  014601aa8b8ccac6c68d1cdf83284647408fe1b742a41c0d9d491532221bf64e
```

- boot-args：`-vi2c-force-polling revpatch=sbvmm,cpuname slide=98 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 mtkfe=native mtknativeif=1`
- `Kernel/Block`：排除 `IONDRVSupport`（`MinKernel 24.0.0` 起）
- `AMFIPass.kext`：启用
- `Kernel/Add`：24 条全部启用
- **不要在未安装驱动时使用**

### `EFI/OC/config-logging.plist`（临时排错）

```
SHA-256  9306b82b33dd74d164f171d2a2103adbf77333b8d29797ebffc1863a8abbb358
```

- 同日用配置，仅差异：`Misc/Debug/Target=67`（文件 + 屏幕）
- 日志写到 EFI 卷根目录 `opencore-YYYY-MM-DD-HHMMSS.txt`
- 需要 `EFI/OC/Logs/` 目录存在，否则 OpenCore 静默放弃写文件

### 三份共同的 ACPI 与补丁

6 张 SSDT：`SSDT-EC` / `SSDT-PLUG-ALT` / `SSDT-USB-Reset` / `SSDT-USBX` / `SSDT-XOSI` / `SSDT-LID0`

```
SSDT-LID0.aml  SHA-256  de130ada1115090d6d510310f5b3c58964b84166dfca2d8069ab4d04f2775df3
```

ACPI 补丁两条：

| # | 作用 | 范围 |
|---|---|---|
| 0 | `_OSI` → `XOSI` | 未限定签名（依赖 SSDT-XOSI） |
| 1 | `_LID` → `XLID`（5 字节唯一匹配） | **仅 DSDT** |

> 第 1 条是 `SSDT-LID0` 的配套：把固件 `_LID` 改名，让 SSDT 里的 `_LID` 生效且不冲突。**必须限定 `TableSignature=DSDT`**，否则会改到自己的 SSDT。

## 二、OpenCore 二进制

同一份 OpenCore 1.0.9 RELEASE：

| 文件 | SHA-256 |
|---|---|
| `BOOT/BOOTx64.efi` | `d0163dfbe5d2ea46aececd7d7349acfa5b75dfed2993e8489816f3dda71914c8` |
| `OC/OpenCore.efi` | `f794cf95fab7b89fe66b0a43afdc057729ea705a612b3363ab3b960f11b550a2` |
| `OC/Drivers/OpenRuntime.efi` | `c67be56660047237360df5eb7f080a2b13129d68e829bee9ad0230e45d516be8` |
| `OC/Drivers/OpenHfsPlus.efi` | `ebc5d139ecfae078dcd618e72e7b2e229de5d60cca3d5edfef995e2f43b7ed31` |

1.0.9 不是官方 Releases 页当前最新稳定版；本地 ZIP 与 Dortania 2026-11-08 构建摘要不同，精确构建来源未独立验证。不要盲目降级到 1.0.8。

## 三、静态检查

本次用脚本做了等效的结构审计（`ocvalidate` 可执行文件不在手边，**未重跑**）：

```
三份 config：
  ACPI 引用存在              ✅
  kext BundlePath/可执行文件  ✅
  UEFI 驱动引用存在          ✅
  重复 BundlePath           无
  SMBIOS 四项清空            ✅
  DisableIoMapper=true      ✅
  ProvideCurrentCpuInfo=true ✅

ERROR 0 / WARN 0
EFI 文件总数 77（含 SHA256SUMS.txt）
```

`EFI/SHA256SUMS.txt`：76 个被清单文件（加清单自身共 77 个），`sha256sum -c` 全部通过，无漏列。

**建议使用者自行用同版本 `ocvalidate` 再校验一次实际部署的那份 config。**

## 四、真机验证（2026-11-30 ~ 12-01）

测试机：macOS 26.7.3（25G342），OpenCore 1.0.9，NullMoth 3.x，WTLWireless 0.15.5。

### 已通过

| 项 | 证据 |
|---|---|
| 冷启动 | 关机 + 拔电 + 放电 30 秒后正常启动 |
| 有线网络 | RTL8125 / en0 正常 |
| Wi-Fi | 原生菜单，`en2`，热点与 5 GHz 网络均 HTTP 200 |
| 蓝牙冷启动 | 三段全量重传 447,872 字节 / 2699 ms / 0 丢包 |
| 蓝牙热启动 | 只补 1 段 41,472 字节 / 1386 ms / 0 丢包 |
| 蓝牙稳定性 | 10 分钟协议 PID 不变、0 份新增 `.ips` |
| 合盖 | `AppleClamshellState=No`，本次启动 0 次 Clamshell Sleep |
| 摄像头 | UVC 识别，QuickTime 预览正常 |
| 麦克风 | Realtek Internal Analog，电平正常 |
| 音频输出 | `Realtek (0x0287) (Analog 2.0+HP/2.0)` |
| 240 Hz | 模式表含 `2560x1600@240`，可切换并保持 |

### 未通过 / 未验证

| 项 | 状态 |
|---|---|
| Apple ID | 认证通过、令牌不落地，见 `docs/APPLE-ID.md` |
| HiDPI | 三条路径均失败，驱动未实现 scaler |
| 双低音功放 | AW88399 无驱动，当前 2.0 |
| 睡眠 | 全局禁用（`SleepDisabled=1`） |
| 240 Hz 物理刷新 | **未做**独立测量（高帧率相机/外部采集） |
| 私人 Wi-Fi 地址 | 发行版不可关闭（等上游合并 PR #15） |
| `SecureBootModel=Default` | 未验证（当前 `Disabled`） |
| 无 T2 机型 SMBIOS | 未验证 |

## 五、公开版与私有版的差异

- 拆成安装版 / 驱动后版 / 日志版三份
- 四个 OpenCore EFI 二进制统一为同版本 RELEASE
- 移除 Apple `HfsPlus.efi`、`apfs_aligned.efi`，改用 OpenHfsPlus + OpenCore APFS jumpstart
- 移除 `NullMothSafe.efi` 与 1401 恢复工具条目
- SMBIOS / 旧 config 备份 / 日志不公开
- WTLWireless 用**官方 0.15.5 发行版**，不是测试机构建

**公开 EFI 与私有 EFI 不是逐字节相同。** 如果启动异常，先检查是不是缺少 `HfsPlus.efi` / `apfs_aligned.efi`。

## 六、使用前必须完成

1. 生成自己的 SMBIOS（`docs/SMBIOS.md`），确认 ROM 与 en0 MAC 对应
2. 用同版本 `ocvalidate` 校验实际部署的 config
3. 保留可启动备份和独立 Recovery / 无 NVIDIA 入口
4. 先验证 60 Hz、键盘、有线网络、冷启动；不要同时升级 Wi-Fi、蓝牙、显卡或 EDID
5. 240 Hz 与 Apple ID 不要作为日用前提
