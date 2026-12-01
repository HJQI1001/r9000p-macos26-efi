# 项目时间线（脱敏）

记录测试机从构建 EFI 到 macOS 桌面的主要里程碑。具体的序列号、MAC、IP、SSID、蓝牙地址、账户和原始日志均未公开。

## 2026-11-21

- 完成原 U 盘完整备份、Apple 恢复镜像完整性/签名核验。
- 用 OpenCore 1.0.9 + AMD Vanilla patches 构建 EFI；进入恢复环境，磁盘枚举正常。
- 安装 macOS 26 到内置 NVMe 的独立 APFS 空间。
- 修复启动菜单和恢复项；菜单键盘曾间歇失灵，后续用倒计时/输入模式调整绕过，不等于根治。
- 全核联网时出现 `fq_codel` 时间戳 panic；临时 `cpus=1` 作为诊断对照。
- 首次设置阶段出现白屏/卡顿；确认单核不是白屏的修复。

## 2026-11-22

- 移除 `cpus=1` 后再次出现 `fq_codel` panic；公开同类案例指向 AMD TSC 不同步。
- 加入 `ForgedInvariant.kext` 做 TSC 同步；EFI 继续保留可回退配置。
- 通过 1401 Mac 3.0 + NullMoth 3.0 安装 RTX 5060 驱动；四个 NullMoth kext 加载，Metal 可用。
- 进入桌面；内屏为 2560×1600@60；Windows 侧同一屏可 240。
- 用只读 Windows 采证确认：Windows EDID 为 512 字节，第二扩展块是 DisplayID 2.0，240 时序在其中；macOS 读到 384 字节且该块为零。
- 尝试 384 字节 EDID override：第一次约 234 fps，第二次冷启动掉 640×480；认定当前驱动 DSC/模式协商不可复现，封存 240。
- 640×480/黑屏时发现 NVRAM `nullmoth-backlight=02 00 00`；删除该键后恢复 2560×1600。后续源码核验表明它是 logical target 0（约 5%），不是严格电气零，保留为定向排查项而非所有黑屏的根因。
- 音频：NMXAudio 提供立体声；双 AW88399 低音功放仍未驱动。
- Wi-Fi：WTLWireless 核心可用，命令行连接；25G342 不在 Native 白名单，没有原生菜单。
- 蓝牙：三件套驱动层 ready，但 `bluetoothd` 因补丁偏移不匹配崩溃；三项禁用。
- SMBIOS：使用 macserial 生成新的 MacBookPro16,2 序列号/MLB，UUID 重生成，ROM 改为 en0 MAC；Apple ID 仍待用户侧验证。
- 公开项目：移除个人身份、MAC/IP/SSID、旧 config 备份、原始日志；替换 Apple HfsPlus/apfs 驱动；拆分安装/驱动后 config；准备本仓库。

## 2026-11-27

- 五路并行研究启动引导、网络/TSC、显卡/显示、无线/音频/输入、电源/睡眠/ACPI。
- 候选包将 `TakeoffDelay` 调为 5000 微秒、驱动后倒计时调为 5 秒、日用配置关闭 `SysReport`、禁用已超出 Darwin 25.6.0 范围的旧 Visual 补丁。
- 四个 OpenCore EFI 二进制统一为本地同版本 RELEASE 包；新增驱动后临时 `config-logging.plist`（`Target=65`）。
- 网络/TSC 不做推测性改动；保留 ForgedInvariant 1.5.0、全核启动、当前三条时序补丁中的两条适用项。
- 240 Hz 继续封存；确认 NVIDIA 620.70.06 的 2048 字节缓冲支持 DisplayID 2.0，问题转向 eDP/DSC/scanout 与恢复保障。
- WTLWireless 0.15.5、NullMoth/1401 3.1 列为独立升级候选；蓝牙 BT-B1/B2、AW88399、原生 Wi-Fi 均保留门禁，未在候选 EFI 中启用。
- 候选通过三份 `ocvalidate`、静态审计、75 个文件（74 项 SHA-256 清单）和脱敏扫描；尚未部署或真机验证。

## 2026-11-30

- WTLWireless/LegionBtFix 维护者反馈：25G342 与 25G332 使用相同内核，0.15.0 的 Native 可匹配；需要补 Native 条目和 `mtkfe=native mtknativeif=1`。
- 维护者同时确认 LegionBtFix 0.3.0 使用 masked byte window，且 `Application Triggered Fault` 单次报告不一定是崩溃循环；需用 PID 和报告数量判断。
- 私有 F: 已备份活动配置，部署 0.15.0 + Native + 蓝牙三项的最小复测配置，并通过 `ocvalidate`；真机结果待采集。

## 2026-12-01

**Wi-Fi 原生菜单跑通**

- 按上游作者指导补齐三件事：`Kernel/Add` 的 Native 条目、`mtkfe=native mtknativeif=1`、`NVRAM/Delete` 里的 `boot-args`（否则 OpenCore 报 `ignored, exists`，参数写不进去）
- 确认 `25G342` 与 `25G332` 内核布局相同，Native 可按 25G332 的 ABI 行匹配
- 仓库改用官方 0.15.5 发行版；自建测试版（fork `tahoe-wcl-ready-25g422` + PR #15）验证了"关闭私人地址 → 用出厂 MAC"，等上游合并后再切

**蓝牙跑通**

- 三件套全部启用：`BlueToolFixup` → `LegionBtFix` → `WTLWirelessBt`
- 冷启动三段全量重传：447,872 字节 / 1792 块 / 2699 ms / 0 丢包
- 热启动只补第三段：41,472 字节 / 166 块 / 1386 ms
- 10 分钟协议 PID 不变、0 份新增 `.ips`

**合盖误判消除**

- `SSDT-LID0.aml` 让 `_LID` 恒返回 1，配套 DSDT-only 的 `_LID → XLID` 5 字节补丁
- 结果：`AppleClamshellState=No`，本次启动 0 次 Clamshell Sleep
- **屏幕仍随开合盖亮灭**——EC 按实际开合状态直接控制背光，不经过系统电源管理
- 代价：系统认为盖子常开，合盖后继续运行、继续发热，不可合盖装包

**240 Hz 转为可用**

- 驱动更新后模式表直接包含 `2560x1600@240`（共 27 个模式），不再需要 EDID override
- 推翻此前"封存（No-Go）"的结论；旧的 384 字节 override 路线不再使用
- 未做独立物理刷新测量，见 `DISPLAY-240HZ.md`

**HiDPI 验证失败**

- 三条路径全部失败：EDID 覆写 89 条 → 系统不采纳；虚拟屏镜像 → 强制同尺寸时序；直接选 HiDPI → 驱动设置失败回退
- 根因：`IOFBScalerInfo` 几乎全零；内建屏 109 个模式的缓冲全部等于逻辑尺寸，驱动只实现"时序 = 缓冲"的 1:1 路径

**Apple ID 排查**

- 认证能过（密码 + 2FA），令牌不落地、账户记录零写入
- 换用网页可登录的账号同样失败 → 账号侧排除，指向设备身份层
- 记录三个假设：待接受条款、`SecureBootModel=Disabled`、T2 机型要求安全隔区
- `built-in` 实测被 `RTL812xLucy` / `WTLWireless` 覆盖为 `<00>`
- 详见 `APPLE-ID.md`

**亮度根因定位**

- `NVRMBacklightHandler::applyFire` 单槽信箱 + 16 位面板拆成 `0x722`/`0x723` 两次 1 字节 AUX 写，非原子
- 读回恒 0，映射 5%–100%，且 `DisableVariableWrite` 导致不记忆
- 配置层无解，改为硬件 80% + 软件 Gamma

## 来源

本文是测试机本地记录；外部技术来源见 `SOURCES.md`。Windows EDID/240 Hz 数据为本地只读采证，未公开原始 DxDiag/MAC/IP。