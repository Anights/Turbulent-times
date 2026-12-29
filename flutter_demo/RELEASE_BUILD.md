# release 包重新加密与打包流程

适用环境：AiCode 容器（Debian aarch64 PRoot，Flutter 3.27.4 + Android SDK 35）。
产物：仅 arm64 的 release APK，含 AES 加密数据与正式签名。

## 文件分工

| 路径 | 作用 | 是否进 APK |
| --- | --- | --- |
| `assets/data/*.json` | 明文数据源，日常编辑的就是它 | 否（只留在工程里） |
| `assets/enc/*.bin` | 加密产物 + manifest.bin 完整性清单 | 是 |
| `lib/data/asset_keys.dart` | 加密脚本自动生成的密钥常量 | 是（编译进代码） |
| `tool/encrypt_assets.dart` | 加密脚本，改 JSON 后运行 | 否 |
| `android/app/release-key.jks` | 签名 keystore（alias=key） | 否，勿外传 |
| `android/key.properties` | keystore 路径与密码 | 否，勿公开仓库 |

## 日常流程（改数据后重新出包）

### 1. 编辑数据

直接改 `assets/data/*.json`，与以前一样。新增 JSON 文件也放这里；
加密脚本会自动扫描全部 JSON，无需改配置（但新文件要在 `lib/data/app_data.dart`
里接线才会显示，见文末「新增 JSON」）。

### 2. 校验 JSON

改坏了 JSON 会导致对应板块为空并触发警示卡，先校验一遍（python3 会报出具体行号）：

```bash
cd ~/workspace/flutter_demo
for f in assets/data/*.json; do python3 -m json.tool "$f" > /dev/null || echo "格式错误: $f"; done
```

### 3. 加密

```bash
export PATH=/root/.local/flutter-3.27.4/bin:$PATH
cd ~/workspace/flutter_demo
dart run tool/encrypt_assets.dart
```

成功的标志：逐文件打印加密结果、最后输出「回读验证通过」并重新生成
`lib/data/asset_keys.dart`。脚本会**复用已有密钥**（仅重新生成 manifest），
保证热更新下发的密文能被已安装的旧版本 APK 解密；首次运行才会生成新密钥。
切勿删除或手动改写 `asset_keys.dart`，密钥一变所有旧 APK 全部解密失败，
热更新体系失效（详见 UPDATE_WORKFLOW.md 第 2.3 节）。

### 4. 打包

```bash
export ANDROID_HOME=/root/android/sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
export PATH=/root/.local/flutter-3.27.4/bin:$PATH
flutter build apk --release --target-platform android-arm64
```

改数据（不动代码）时增量构建约 2~3 分钟。产物：
`build/app/outputs/flutter-apk/app-release.apk`

### 5. 验证（可选但建议）

```bash
A=build/app/outputs/flutter-apk/app-release.apk

# 包里不应有任何明文数据 JSON（AssetManifest.json 等框架文件除外）
unzip -l $A | grep -i "assets/data"

# 加密资产应为 19+1（manifest）个 .bin
unzip -l $A | grep -c "assets/enc/.*\.bin"

# 签名验证，应输出 CN=manual_turbid
~/android/sdk/build-tools/35.0.0/apksigner verify --print-certs $A
```

装到手机确认能正常启动、数据完整后即为可上架版本。

### 6. 发布数据更新（启用热更新后必做）

加密脚本同时会在 `release/` 目录生成热更新发布产物：
`release/remote-manifest.json`（数据版本号 + 各密文 SHA256）与 `release/enc/*.bin`。
把这两项上传到 GitHub 数据仓库根目录，用户端下次启动即自动获取：

```
数据仓库/
  remote-manifest.json
  enc/*.bin
```

不改这一步的话，加密只是更新了 APK 内置数据，已装用户收不到热更新。
仓库地址已配置为 `https://github.com/Anights/Turbulent-times`
（数据热更新读取 **ceshi 分支**，见 `lib/data/update_service.dart`）。

### 7. 发布 App 整包更新（可选）

1. 改 `pubspec.yaml` 的 `version:`（versionName+versionCode，versionCode 必须递增）；
2. 打 release 包（本节流程）；
3. GitHub Releases 打 tag（`v1.0.0` 格式，与 versionName 一致）、
   写更新日志（正文中写 `[force]` 可强制更新）、上传 APK、Publish。
   用户端在主页「检查App更新」检测（`lib/update/update_manager.dart`
   已指向 `Anights/Turbulent-times`）。

## 新增 JSON 文件

- 加密与打包层：放进 `assets/data/` 即可，自动生效。
- 显示层：需要在 `lib/data/app_data.dart` 接线。丹方类文件只需把文件名加进
  `load()` 中的 `['recipes.json', 'pills.json']` 列表；全新板块要加数据模型与
  `_loadOr` 加载段，参照现有板块写法。

## 故障排查

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 启动闪退，日志含 `dedup_instructions is false in snapshot` | AOT 快照与引擎不匹配（gen_snapshot 被换回或缓存回填了旧 app.so） | `flutter clean` 后重新打包；若刚升级过 Flutter 或跑过 `flutter precache`，先重做 gen_snapshot 包装脚本（见下条） |
| 构建报 `Failed to find .../gen_snapshot` 或又出现 dedup 闪退 | Flutter 升级 / precache 覆盖了引擎产物 | 按 `~/.aicode/docs/advanced/build-flutter-release.md` 第 3 节重做 qemu 包装脚本 |
| 启动后某些板块为空，主页出现警示卡 | 对应 JSON 格式错误或被改动内容无法解析 | 回到第 2 步校验 JSON，DataErrorPage 里会列出具体文件与原因 |
| 启动后全部板块为空、提示完整性校验失败 | assets/enc 与 asset_keys.dart 不配套（比如只跑了脚本没重新打包，或手动改了生成文件） | 重跑加密脚本 + 重新打包 |
| `flutter: command not found` | 终端没带 PATH | 按第 4 步 export 三行环境变量 |
| `No Android SDK found` | 缺 ANDROID_HOME | 同上 |

## 环境维护注意

- `flutter upgrade`、`flutter precache` 会覆盖引擎产物目录，需要重做
  gen_snapshot 的 qemu 包装脚本（`android-arm64-release` 下 linux-x64 与
  linux-arm64 两个目录）。
- 换过 gen_snapshot 后必须 `flutter clean` 再打包，否则构建系统可能从
  `.dart_tool/flutter_build` 缓存回填旧的 app.so（表现为 30 秒就"构建完成"）。
- 快照是否正确可查特征串：`strings build/app/intermediates/flutter/release/arm64-v8a/app.so | grep product`，
  正确为 `product ... dedup_instructions ... arm64 android`。
- keystore 丢失将永远无法对已上架应用发更新，请备份 `release-key.jks` 与
  `key.properties`（如换用 Mac 上的正式 keystore，需同步改 storeFile 并重新打包）。
