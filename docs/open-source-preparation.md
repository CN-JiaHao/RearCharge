# 1.3.4 开源整理验证

日期：2026-12-01。本记录描述公开源码的整理、本地验证与首次云端构建。源码已上传至 [NiToot/RearCharge](https://github.com/NiToot/RearCharge)，真机验收仍未完成。

## 整理内容

- README 包含功能、安装、读数说明、构建入口、项目来源和四张代码生成的演示图。
- 保留 GPL-3.0、上游作者信息与 Shizuku API 许可声明；区分 MRSS 代码基础、ChargeMeter 设计参考和第三方依赖。
- 补齐 Gradle wrapper、签名配置示例、贡献及发布指南；GitHub 工作流固定 Actions 提交，不包含发布密钥或自动发布权限。
- 导出完整源码快照，排除密钥、本机配置、缓存、旧发布文件、编辑器统计及内部工作笔记。快照不携带原开发目录的 Git 历史和上游远程地址。
- 补齐 47 条已有英文文案的 `values-en` 声明，移除已经没有引用的 `RearChargeLabel`、`RearChargeValue` 两段旧样式，解决完整 Android Lint 检查发现的资源错误。保留用户确认的界面排版和充电逻辑。

## 本地验证结果

使用公开快照的独立副本，未复制发布密钥或原目录的本机配置。工具版本见 [BUILDING.md](BUILDING.md)。

| 检查 | 结果 |
| --- | --- |
| 锁文件依赖安装 | `flutter pub get --enforce-lockfile` 通过 |
| Flutter 静态分析 | 无问题 |
| Flutter 全量测试 | 11 项通过 |
| Java 逻辑测试 | 203 项断言通过 |
| 界面预览 | 24 个组合生成；README 四张示例图已检查 |
| 独立副本 APK 构建 | ARM64 release 构建通过；资源整理后 release 再构建通过 |
| Android Lint | `:app:lintRelease` 通过，0 个错误、61 条警告 |
| 工作流静态检查 | Actionlint 1.7.12 通过 |
| GitHub Actions | [首次运行](https://github.com/NiToot/RearCharge/actions/runs/46609587443)通过分析、Flutter / Java 测试、ARM64 APK 构建、Android Lint 及开发签名产物上传 |
| 公开源码包 | 文件范围、常见敏感内容模式、文档及图片本地链接、ZIP 解压和文件一致性检查通过 |

Android Lint 剩余警告包括隐藏系统 API、未使用的上游资源、无障碍及布局提示等，未将这些警告描述为已修复。没有新增全局忽略规则或 Lint baseline。本地构建曾因 Maven TLS 握手失败中断；从 Maven Central 获取同一依赖并校验仓库提供的摘要后，重新执行构建和 Lint 通过，未关闭 TLS 校验。

## 边界

验证产生的是开发签名包，不替换已经交付的 1.3.4 发布 APK；该发布 APK 的 SHA-256 未变。最新源码 ZIP 与校验文件随同版本 Release 附件提供。

首次 GitHub Actions 验证的代码提交为 `4a188031a8d8529a977d752775e9b06c52bed4d2`；此后的发布入口和验证记录更新仅涉及文档。未进行小米 17 Pro 真机安装、锁屏与物理背屏测试。使用时按[使用说明](RearCharge-1.3.4-使用说明.md)完成设备验收，代码层面的详细验证见 [1.3.4 验证记录](charging-1.3.4-validation.md)。
