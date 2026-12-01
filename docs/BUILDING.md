# 构建与预览

## 环境

| 工具 | 本项目验证版本 |
| --- | --- |
| Flutter / Dart | 3.32.8 / 3.8.1 |
| JDK | 17 |
| Android SDK / Build Tools | 35 / 35.0.0 |
| Android NDK | 27.0.12077973 |
| Gradle / Android Gradle Plugin | 8.13 / 8.12.1 |

安装 Flutter、JDK 和 Android SDK，将 Flutter 的 `bin` 加入 PATH，并设置 `JAVA_HOME` 与 `ANDROID_HOME`。执行 `flutter doctor` 检查环境，接受 Android SDK 许可。NDK 由 Gradle 按项目指定版本安装。

`android/local.properties` 由 Flutter 在本机生成，包含本机工具路径，不提交到仓库。PowerShell 7 用于在 Windows、Linux 与 CI 上运行同一份 Java 逻辑测试。

## 测试与构建

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
pwsh -File scripts/Test-Core.ps1
flutter build apk --release --split-per-abi --target-platform android-arm64 --no-pub
```

输出：`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`。

原生 Lint：构建后在 `android` 目录运行 `bash ./gradlew :app:lintRelease`；Windows 使用 `./gradlew.bat :app:lintRelease`。

## 签名

没有 `android/key.properties` 时，release 构建使用开发签名，适合测试。发布前将 `android/key.properties.example` 复制为 `android/key.properties`，填入自己的签名文件路径、别名和密码。

签名文件建议存放在仓库外。真实 `key.properties`、密钥文件和本机路径已加入忽略规则；不要把它们上传到 GitHub。保管好发布密钥，后续覆盖升级需要保持签名一致。

现有 1.3.4 发布 APK 的证书 SHA-256：

```text
9af64183368e618245d9525bbfbf963afed7061ffad4dadb47df8a41f4b3497d
```

这是可公开核对的证书指纹，不是私钥。自行使用其他证书构建的 APK，不能直接覆盖这份发布包。

## README 预览图

图片由 Flutter 测试绘制，内容是演示数据。设置 `CAPTURE_CHARGE_PREVIEWS=1` 后运行：

```sh
flutter test test/charge_panel_preview_test.dart test/dashboard_test.dart --no-pub
```

在 PowerShell 中先设置 `$env:CAPTURE_CHARGE_PREVIEWS='1'`。可用 `CAPTURE_CHARGE_FONT` 指定本机有使用权的中文字体文件；Windows 默认尝试系统微软雅黑。非 Windows 环境请显式指定中文字体。字体文件不随源码分发。

PNG 输出到 `build/layout-previews/`，README 使用的固定示例放在 `docs/images/`。只在有意更新示例图时按以下映射复制文件：

| 生成文件 | README 文件 |
| --- | --- |
| `classic.png` | `docs/images/rear-classic.png` |
| `trend-temperature.png` | `docs/images/rear-temperature.png` |
| `ring.png` | `docs/images/rear-ring.png` |
| `dashboard.png` | `docs/images/dashboard.png` |

## CI

`.github/workflows/build.yml` 在推送、Pull Request 或手动触发时执行分析、Flutter 测试、Java 逻辑测试、ARM64 构建与 Android Lint。第三方 Actions 固定到提交 SHA。

CI 不读取发布密钥、不要求 PAT、不自动发布 Release。上传的 `RearCharge-ci-arm64` artifact 是开发签名的 release 变体；正式 APK 按[发布指南](PUBLISHING.md)单独签名和发布。
