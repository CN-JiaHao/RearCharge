# 发布到 GitHub

## 仓库内容

建议仓库名 `RearCharge`，描述：

> 小米 17 Pro 背屏充电仪表盘：Shizuku 免 Root、实时功率、RGB 配色与温度提醒。

公开源码保留 `LICENSE`、项目来源、所有源码与测试、Gradle wrapper、构建配置和 `docs/images/` 示例图。不上传 `.git` 目录、签名文件、真实 `key.properties` / `local.properties`、`build/`、`dist/`、本机工具链、编辑器统计和内部工作笔记。

准备好的源码文件夹是一个不带远程地址的发布快照。将其内容提交到你自己的 GitHub 仓库，保留隐藏的 `.github`、`.gitignore`、`.gitattributes` 文件。不要仅上传 ZIP 文件作为源码仓库；ZIP 可作为 Release 的对应源码附件。

本地开发目录原先的 `origin` 指向 MRSS 上游，上传前务必用 `git remote -v` 确认目标属于你自己的仓库。此说明不代替实际创建仓库或推送操作。

## 首次推送

在准备好的源码文件夹中执行 `git init -b main`，添加文件并提交，然后将自己的仓库地址设置为 `origin` 后推送。已有 `.git` 的开发目录应先核对远程地址，不要把改造版直接推到上游。

README 的图片、指南和许可链接使用仓库内相对路径，无需替换用户名；源码快照中的 `docs/images/` 必须一并提交。

## 发布 1.3.4

1. 推送源码后检查 Android CI。CI 产物是开发签名测试包，不作为原发布签名包的覆盖升级版。
2. 用自己的发布密钥构建，或使用已交付的同签名 `RearCharge-1.3.4-arm64.apk`；核对包名、版本号、证书和 SHA-256。
3. 在 GitHub 创建标签 `v1.3.4` 及 Release，先保存草稿并核对说明。
4. 附上 APK、同版本源码 ZIP、校验记录和使用说明。源码须对应实际发布 APK；不要把签名私钥放入附件。
5. 写明该版本的测试范围：203 项 Java 断言、11 项 Flutter 测试已通过，但小米 17 Pro 真机锁屏、物理背屏及后台存活尚待验收。发布后再根据真机反馈补充系统版本和结果。

准备文档、通过本地测试或生成 APK 均不代表 GitHub Actions 已运行。本仓库工作流只测试并上传 artifact，不会自动创建公开 Release。

## 签名与升级

保持发布签名不变，才能覆盖同包名的已安装版本。开发测试包使用开发证书，不能冒充已发布的正式签名包。私钥只在本地保存；若以后引入云端正式签名，应使用 [GitHub Actions Secrets](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets)，而非提交密码或私钥到仓库。

构建命令与证书指纹见 [BUILDING.md](BUILDING.md)。
