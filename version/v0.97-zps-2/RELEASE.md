# FlClash HarmonyOS v0.97-zps-2 更新说明

**ARM64 预发布版 · 未签名 · 待真机验收**

V2 重点处理短暂断网后代理未恢复、快速启停后界面与系统状态不一致，以及 AI-Guard 在长探测间隔下无法接管的问题。保留桌面卡片和个人版标识。应用本身不检查或下载更新，订阅、规则和地理数据仍可更新。

[下载 HAP](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/download/v0.97-zps-2/FlClash-v0.97-zps-2-arm64-unsigned.hap) · [完整源码（含子模块）](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/download/v0.97-zps-2/FlClash-v0.97-zps-2-source.tar.gz) · [SHA256SUMS](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/download/v0.97-zps-2/SHA256SUMS) · [验证报告](https://github.com/manboow/FlClash-HarmonyOS-zps/blob/main/version/v0.97-zps-2/RESULTS.md)

## 从 V1 升级前

1. 先导出并妥善保存 V1 备份。包名沿用 `com.follow.clashzza`，平台版本为 `0.9.7`，构建号从 `2026122201` 升至 `2026122702`。
2. **需要三轮接管的用户请修改配置。** 在包含两个不同静态叶节点的 `fallback` 组内添加 `concord-pair-guard: true`。仅沿用旧组名会执行普通回退策略。订阅刷新可能覆盖修改，请在本地覆写中保留此字段。
3. 先校验未签名文件，再用 HoKit 和与 V1 匹配的开发者身份重签，尝试覆盖安装。若系统拒绝升级，请保留旧应用和数据，避免卸载。详见[配置示例、回滚与真机验收表](https://github.com/manboow/FlClash-HarmonyOS-zps/blob/main/version/v0.97-zps-2/README.md)。

## 这次改了什么

|场景|V2 行为|
|---|---|
|Wi-Fi 短断后连回原网络|即使 500 毫秒内网络 ID 和 DNS 均未改变，也会通知内核恢复。单独更新 DNS 不重置接口。|
|切网期间内核回复慢|串行下发更新，成功确认后才记录状态。旧订阅的迟到回复不再覆盖新状态，结果不明时有限重试。|
|卡片与应用交替启停 VPN|区分用户意图、内核和系统 TUN 状态。超时后核对真实运行状态，清理失败时保留资源句柄以便重试。|
|后台任务申请中取消|迟到的授权会被释放。同一会话不会因重复通知反复申请。|
|内核意外断开后回到前台|仅在此前确认运行、仍有运行意图且启用自动运行时尝试恢复。手动停止、关闭自动运行或进入排除网络会取消挂起恢复。|
|AI-Guard 长间隔探测|按有效完整轮次计数，修复超过 30 秒就清空计数的问题。共享同一网址的探测分别判断预期状态。|

主节点连续失败 3 轮且当轮备用可用时接管。正常回切要求主节点连续成功 6 轮、备用驻留至少 120 秒。备用连续失败 3 轮且主节点可用时紧急回切。双节点都不可用时保持选择，手动固定优先。探测轮次不等同于固定秒数，切换可能中断已有连接。

## 验证与限制

[同一提交的 4 个构建任务全部通过](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470)。ArkTS 模拟回归 79 项通过，Rust 367 项通过、3 项忽略。Flutter 静态分析无问题，定向测试 70 项通过，全量测试 6,859 项通过、86 项跳过。定向与全量有重叠。

本次尚未验证同签名覆盖安装、真实 V1 备份导入、锁屏长驻和真实弱网切换。系统强杀整个应用后的自动恢复也没有保证。请保留 [V1 版本](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/tag/v0.9.7-zza.1) 和升级前备份。

未签名 HAP 的 SHA-256 为 `119b3f2f0fc4b7bfcc965b83054254369e3894186c80244d76496b7bf2570fb0`。重签后文件哈希会改变。
