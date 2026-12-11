---
name: flutter-build-env
description: 容器内 Flutter Android 构建环境已部署完成（2026-12-10），含路径、版本与待办配置项
---
# 容器 Flutter 构建环境（已部署 2026-12-10）

按文档 https://aicode.murk.top/md/advanced/build-flutter-app.md 部署，全部验证通过。

## 已安装
- JDK: OpenJDK 17.0.21（apt，JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64）
- Android SDK: /root/android/sdk（platforms;android-35、build-tools 33.0.1 + 35.0.0、platform-tools 37.0.3，腾讯镜像 SDK_TEST_BASE_URL 安装）
- ARM64 二进制: lzhiyong/android-sdk-tools 35.0.2 静态版已覆盖 build-tools 两个目录与 platform-tools（aapt2 2.19-OS 验证通过）
- Flutter: /root/.local/flutter-3.27.4（3.27.4，Dart 3.6.2 linux_arm64）
  - dart-sdk 为官方源手动安装（flutter-io.cn 当时 522/超时不可达），engine.version=82bd5b7209295a5b7ff8cae0df96e7870171e3a5，stamp 已写
- 环境变量已持久化到 ~/.bashrc（JAVA_HOME/ANDROID_HOME/PATH；FLUTTER_STORAGE_BASE_URL 默认注释掉，走官方 storage.googleapis.com）

## 已配置
- ~/.gradle/gradle.properties: android.aapt2FromMavenOverride=/root/android/sdk/build-tools/35.0.0/aapt2
- Flutter SDK 内 3 处 gradle 文件已把 google()/mavenCentral() 换成阿里云镜像（settings.gradle.kts、resolve_dependencies.gradle、dependency_version_checker.gradle.kts）；flutter 升级会被覆盖需重改

## 项目侧配置（已在 flutter_demo 完成，新建项目照做）
- android/settings.gradle 的 pluginManagement 仓库：google/mavenCentral/gradlePluginPortal → 阿里云 google/central/gradle-plugin 三个仓库
- android/build.gradle 的 allprojects 仓库 → 阿里云 google/central
- android/gradle/wrapper/gradle-wrapper.properties 的 distributionUrl → mirrors.huaweicloud.com/gradle/gradle-8.3-all.zip
- android/gradle.properties → -Xmx2G -XX:MaxMetaspaceSize=1G（容器内存约 4G，防 OOM）

## 用户自维内容（2026-12-12 起）
- 用户自己编辑 assets/data/*.json 维护内容（meta 群号 789816553、标题浊世江湖手册；应用名浊世江湖·手册，图标 ~/workspace/icon.png）
- 用户曾把 meta.json 写坏（groups 数组缺 ] 多逗号）导致启动报错；现已改为按文件容错加载：单文件解析失败只留空对应板块，主页顶部警示卡 + DataErrorPage 详情；给用户改 JSON 后提醒先过 JSON 校验再构建
- 腾讯镜像 sdkmanager 下载偶发 zip 损坏（ZipFile unknown archive），重试即可
- 磁盘紧张（部署后余约 3.8G），中间产物 zip 要及时删
- 本容器 rm/rm -rf 会被安全防护拦截，需 elevate:true 申请授权（目标是自建文件时放心申请）
- 构建命令勿接 | tail；build 命令见文档第 6 节：flutter build apk --debug --target-platform android-arm64
- .kts（Kotlin DSL）文件里 maven 必须写 maven { url = uri("...") }；照搬文档示例的 Groovy 写法 url '...' 会报 Unexpected tokens（踩过：flutter SDK 内 settings.gradle.kts 与 dependency_version_checker.gradle.kts）
- flutter build 必须显式 export ANDROID_HOME，漏掉报 No Android SDK found
- flutter_demo 首次 debug 构建耗时 267s（含下载 Gradle 8.3 + 依赖 + 构建产物）；未设 FLUTTER_STORAGE_BASE_URL 时引擎产物走官方源下载正常
- 产物路径：flutter_demo/build/app/outputs/flutter-apk/app-debug.apk（约 39M，minSdk 21，仅 arm64）