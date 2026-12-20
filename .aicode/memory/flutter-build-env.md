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

## 资产加密（2026-12-20）
- assets/data/*.json 为明文源（用户继续在这编辑），不进 APK；dart run tool/encrypt_assets.dart 加密到 assets/enc/*.bin（AES-256-GCM，nonce 前置，含 manifest.bin HMAC 清单）并生成 lib/data/asset_keys.dart（密钥三段拆分+代码内字符串混合派生，manifest HMAC 常量）
- 用户改 JSON 后必须重跑加密脚本再构建，否则包里数据不更新
- lib/data/asset_crypto.dart 运行时解密+HMAC 校验；校验失败 _decode 报错，走现有 DataErrorPage 兼容降级
- 注意：Dart 下划线常量跨库不可见，asset_keys.dart 生成公开名 k0/k1/k2/s0/s1
- 测试 test/ 三个用例写死旧测试数据断言（dungeon_drops 2 条、测试内功），与当前真实数据不符，改动前就失败，与加密无关；lazy_loading_test 缺 chaosTasks 参数同样预存问题
- 客户端加密边界：密钥可被逆向提取，防拉稿君子不防逆向；需更强保护需服务端数据或 Play Integrity

## release 签名与闪退修复（2026-12-20）
- 闪退根因：容器部署时手动放入的 android-arm64-release/linux-arm64/gen_snapshot 是非 product 编译版本，产出的快照带 dedup_instructions=false，真机 product 引擎加载即崩（SIGABRT，dart_vm_initializer.cc(88)）；debug 走 JIT 不受影响。判断方法：官方 product 版 gen_snapshot 二进制内含「Flag dedup_instructions is false in snapshot」字符串，非 product 版没有
- 修复：按内置文档 advanced/build-flutter-release.md 装 qemu-user-static（deb 解包到 /opt/qemu-user-static，非 apt 安装）+ amd64 glibc（/usr/lib/x86_64-linux-gnu 与 /lib64/ld-linux-x86-64.so.2）；linux-x64/gen_snapshot 改名为 gen_snapshot.x64-real，原路径放 qemu 包装脚本；linux-arm64/ 整目录 cp 自 linux-x64/（错误的手动版已被覆盖）
- 重要：flutter upgrade / precache 重装引擎产物后，两个目录会被覆盖，需重做包装脚本（见内置文档第 3 节）
- 踩坑：换 gen_snapshot 后只删 build/app/intermediates/flutter 不够，flutter 构建系统会从 .dart_tool/flutter_build 缓存回填旧 app.so（30 秒「完成」，实际没跑 AOT）；必须 flutter clean 全清再建。验证快照是否正确看 app.so 里的特征串：正确为「product ... dedup_instructions ... arm64 android」，错误为「release ... no-dedup_instructions ... arm64 linux」
- android/app/build.gradle release：signingConfigs.release + minifyEnabled/shrinkResources true + proguard-rules.pro（空规则，Flutter/插件自带 consumer 规则）
- keystore：容器内新生成 ~/workspace/flutter_demo/android/app/release-key.jks（alias=key，密码沿用 key.properties 原 123456，有效期到 2054）；key.properties 的 storeFile 已指向它
- 用户 Mac 上原 storeFile 是 /Users/.../key.jks（容器内不存在）；如用户后续提供正式 keystore，需替换 release-key.jks 并重签，否则签名不一致
- release APK 约 9.1MB（arm64），签名验证通过，R8 混淆生效（dex 内无业务类名），meta.json 资源完整
- Manifest 已加 android:allowBackup="false"；本地存储为非敏感收藏标记，明文 SharedPreferences 即可，无需加密库