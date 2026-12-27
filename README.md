# FlClash HarmonyOS v0.97-zps-2
## 不提供vpn服务，仅作为容器，不储存数据，不承担责任

**V2 预发布版 · HarmonyOS ARM64 · 未签名**　[下载与版本详情](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/tag/v0.97-zps-2) · [完整源码](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/download/v0.97-zps-2/FlClash-v0.97-zps-2-source.tar.gz)

V2 改进短暂断网恢复、VPN 快速启停、后台任务取消和前台恢复，修复 AI-Guard 长间隔探测计数。自动化验证已通过，真机升级和网络切换仍待验收。

**从 V1 升级请先备份。** 三轮故障接管需要在双节点 fallback 组中显式添加 `concord-pair-guard: true`。只保留旧组名会使用普通 fallback。

[更新说明](version/v0.97-zps-2/RELEASE.md) · [验证报告](version/v0.97-zps-2/RESULTS.md) · [配置、升级和回滚](version/v0.97-zps-2/README.md) · [文件校验和](version/v0.97-zps-2/SHA256SUMS)

## 从源码构建

在包含两个子模块的干净上游检出目录上执行 `bash tools/prepare-source.sh /path/to/FlClash-ohos`。固定提交和补丁顺序以脚本为准，构建任务见 [工作流](.github/workflows/flclash-ai-guard.yml)。

本项目为基于 FlClash 的非官方个人优化版本（Unofficial Personal Optimized Build），主要面向 HarmonyOS / OpenHarmony。感谢原作者及鸿蒙移植项目的贡献；本项目不代表上游官方，也不由上游维护。

- 原始项目：[chen08209/FlClash](https://github.com/chen08209/FlClash)
- 直接上游（鸿蒙移植）：[Kepler16f/FlClash-ohos](https://github.com/Kepler16f/FlClash-ohos)
- 基于上游提交：[178e263](https://github.com/Kepler16f/FlClash-ohos/tree/178e263dd23200ca2ebd667a0f850e8867f6650f)
- 许可证：[GNU GPL-3.0](LICENSE)，保留原始版权及各第三方组件的许可证声明。

本仓库维护个人修改补丁、构建流程及验证记录，问题请在本仓库反馈；非官方版本的问题请勿直接归责于上游。

## 历史版本

[V1 安装包与源码](https://github.com/manboow/FlClash-HarmonyOS-zps/releases/tag/v0.9.7-zza.1) · [V1 原始说明](https://github.com/manboow/FlClash-HarmonyOS-zps/blob/d554943177647474be9fe56495cba4fa5e328944/README.md) · [V1 验证记录](docs/verification.txt)

仓库中的 `tools/check-hap.ps1` 使用 V1 的固定哈希。核对 V2 请使用本版的 SHA256SUMS。
