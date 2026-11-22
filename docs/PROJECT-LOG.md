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
- 发现 640×480/黑屏的根因是 NVRAM `nullmoth-backlight=0`；删除该键后恢复 2560×1600。
- 音频：NMXAudio 提供立体声；双 AW88399 低音功放仍未驱动。
- Wi-Fi：WTLWireless 核心可用，命令行连接；25G342 不在 Native 白名单，没有原生菜单。
- 蓝牙：三件套驱动层 ready，但 `bluetoothd` 因补丁偏移不匹配崩溃；三项禁用。
- SMBIOS：使用 macserial 生成新的 MacBookPro16,2 序列号/MLB，UUID 重生成，ROM 改为 en0 MAC；Apple ID 仍待用户侧验证。
- 公开项目：移除个人身份、MAC/IP/SSID、旧 config 备份、原始日志；替换 Apple HfsPlus/apfs 驱动；拆分安装/驱动后 config；准备本仓库。

## 来源

本文是测试机本地记录；外部技术来源见 `SOURCES.md`。Windows EDID/240 Hz 数据为本地只读采证，未公开原始 DxDiag/MAC/IP。