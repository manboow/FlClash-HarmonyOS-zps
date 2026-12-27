# v0.97-zps-2 候选验证记录

[源代码和构建定义](https://github.com/manboow/FlClash-HarmonyOS-zps/tree/25fac048d5a174cdf8b9ed5e67dff9294db23f9e) · [Actions #52109818470](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470) · [构建产物](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470/artifacts/17978685116) · [机器可读清单](verification.json) · [校验和](SHA256SUMS)

基线 d554943177647474be9fe56495cba4fa5e328944。候选分支 candidate/v0.97-zps-2，提交 25fac048d5a174cdf8b9ed5e67dff9294db23f9e，四项任务全部在该提交第一次运行中成功。验证记录单独提交，避免修改已测试提交。

|任务|通过|失败|跳过或忽略|
|---|---:|---:|---:|
|[Node 24 模拟 ArkTS](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470/job/161129969245)（旧网络 5、新网络 37、VPN 15、后台 22）|79|0|0|
|Concord 配置和分组（8 + 359）|367|0|3|
|[Flutter 定向](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470/job/161133522691)（字段 1、恢复 6、VPN 5、备份等 52、个人版 5、主页 1）|70|0|0|
|Flutter 全量|6859|0|86|

Flutter 静态分析无问题。定向与全量有重叠，不合计。Rust 忽略项为合成报告与两项计时测试。Flutter 跳过数量与 V1 相同。V1 对照中部分新 VPN 用例需要新接口，不能把缺失接口的错误计为故障复现。V1 与本候选的数据库、备份逻辑、模型目录及备份回归文件无差异，CI 通过备份写入和恢复测试。尚未导入机主实际备份。

[ARM64 编译](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470/job/161129968909) 与 [SDK 打包](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52109818470/job/161142332585) 使用同一次运行的库和依赖锁核对结果。下载后核对 GitHub ZIP 摘要、内层文件、候选提交、包名、版本、卡片及 ARM64 ELF 文件。源码包与应用、Concord、Prism UI 工作树的 6305 个跟踪文件逐项比对，包含 71 项修改文件校验及构建脚本固定的 CA 证书摘要。另含构建复制的 AI-Guard 补丁。Concord vendor/boring/test 中的三个 p12 均与上游公开测试夹具一致。

此前 [静态分析告警](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52098786988)、[编辑器字段表不同步](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52102320161)、[额外桌面构建钩子失败](https://github.com/manboow/FlClash-HarmonyOS-zps/actions/runs/52106342121) 已分别修复。最终使用项目字段一致性测试提前校验，同时保留全量回归。详见[升级、回滚及真机验收](README.md)。候选包未签名，尚未完成真机验收。
