# 浊世江湖·手册 — 数据与版本更新完整流程

本文档描述从「修改 JSON 数据」到「加密、发布、用户端自动获取更新」，以及 App 整包发版的完整流程，并整理总结更新功能的原理与实现方法。

---

## 一、更新体系总览

本项目的更新分为**两层**，互不依赖、可单独使用：

| | 层 1：数据热更新 | 层 2：App 整包更新 |
|---|---|---|
| 更新内容 | `assets/data/*.json` 的内容（技能、图鉴、攻略等） | APK 安装包（代码、UI、密钥） |
| 载体 | GitHub 仓库内的 `remote-manifest.json` + `enc/*.bin` | GitHub Releases（tag + APK 资产） |
| 生效方式 | 下载后写入本地缓存，重启 App 生效，**无需重装** | 用户下载 APK 安装新版本 |
| 触发时机 | App 启动 3 秒后静默检查；主页「检查数据更新」按钮手动触发 | 主页「检查App更新」按钮手动触发 |
| 涉及代码 | `lib/data/update_service.dart`、`lib/data/asset_crypto.dart` | `lib/update/update_manager.dart`、`lib/update/update_dialog.dart`、`MainActivity.kt` |

两层更新的共同前提：一个公开的 GitHub 仓库（可复用 App 仓库），国内访问通过 jsDelivr CDN 加速。

---

## 二、数据热更新（层 1）

### 2.1 原理

```
发布端（开发者）                    传输                        用户端（App）
─────────────────              ──────────────              ─────────────────
assets/data/*.json     ─┐
                        ├─ AES-256-GCM 加密
密钥 k0/k1/k2 + secret ─┘   →  assets/enc/*.bin（密文）
                                 │
                                 ├─ SHA256(密文) 汇总
                                 →  release/remote-manifest.json
                                 │        { "version": N,
                                 │          "files": { 文件名: SHA256 } }
                                 ↓
                        上传到 GitHub 仓库根目录
                                 ↓
                            jsDelivr / raw CDN
                                 ↓
                                              App 启动后台拉取 remote-manifest.json
                                              ├─ version ≤ 本地记录 → 已是最新，结束
                                              └─ version 更大 → 逐个下载 enc/*.bin
                                                   ├─ SHA256 比对清单 → 不符则放弃
                                                   └─ 通过 → 写入应用缓存目录
                                                        → 下次启动优先读缓存密文
                                                        → 用 APK 内置密钥解密
```

**安全性设计：**

1. **密文完整性由 AES-GCM 保证**：缓存密文不做 HMAC 清单校验，直接用 APK 内置密钥解密；篡改过的密文解密必然失败，失败即回退打包资产，App 始终可用。
2. **传输完整性由 SHA256 保证**：下载的密文与清单中的 SHA256 比对，防止 CDN 缓存旧文件或下载被截断；任一文件校验失败则整个更新放弃，旧数据保留。
3. **密钥不出明文**：密钥由 `asset_keys.dart` 中三段常量与代码内字符串混合（XOR + 拼接）后 SHA-256 派生，不以明文出现。
4. **密钥必须跨版本稳定**（见 2.3 的关键约束）。

**读取优先级：** 本地已更新缓存密文 > APK 打包密文（`asset_crypto.dart` 中 `encCacheDir` 控制）。

### 2.2 发布流程（每次改数据后执行）

**第 1 步：修改明文数据**

编辑 `assets/data/*.json`（characters、skills、entries、neigong、equipment 等）。JSON 格式必须合法（发布脚本前可用 `python3 -m json.tool` 逐个检查）。

**第 2 步：运行加密脚本**

```bash
cd flutter_demo
dart run tool/encrypt_assets.dart
```

脚本做四件事：

1. 把 `assets/data/*.json` 逐个加密为 `assets/enc/*.bin`；
2. 生成 `assets/enc/manifest.bin`（各密文的 HMAC 清单，同样加密存储）；
3. 回读验证（逐文件解密比对，确保运行时可还原）；
4. 生成 `lib/data/asset_keys.dart`（密钥常量 + manifest HMAC 常量）和发布产物：
   - `release/enc/*.bin` — 所有密文副本
   - `release/remote-manifest.json` — 数据版本号（自动 +1）与各密文 SHA256

**第 3 步：提交代码并上传发布产物**

```bash
git add lib/data/asset_keys.dart assets/enc/ release/
git commit -m "数据更新"
git push
```

然后把 `release/` 目录下的内容上传到数据仓库根目录（结构如下）：

```
数据仓库/
  remote-manifest.json
  enc/
    meta.json.bin
    skills.json.bin
    ...
```

上传方式任选：直接网页上传、`git push` 数据仓库、或 GitHub Desktop。

**第 4 步（用户端）：** App 在下次启动时自动下载并生效；用户也可在主页点「检查数据更新」立即获取（提示「重启应用生效」）。

### 2.3 关键约束与注意事项

1. **⚠️ 密钥复用是热更新的生命线。** `tool/encrypt_assets.dart` 若检测到 `lib/data/asset_keys.dart` 已存在，会沿用其中的 k0/k1/k2 只更新 manifest。**如果密钥变了，所有已安装的旧 APK 都解不开新密文**，热更新全体失效，只能靠层 2 重装。除非有意让所有用户重装，否则绝不要手动改 `asset_keys.dart` 或删掉后重新生成。
2. **数据版本号自动递增**：`release/remote-manifest.json` 中的 `version` 每次运行脚本自动 +1，无需手动管理。若该文件丢失，版本会从 2 重新开始计数——只要比用户本地记录的大就会触发下载，误删后把 version 改大即可。
3. **JSON 改动字段结构时要同步改解析代码**（`lib/data/app_data.dart` 中的 `fromJson`），否则热更新会因解析失败被 `_loadOr` 捕获，分类回退为空列表并在数据错误页提示。
4. **仓库地址配置**：`lib/data/update_service.dart` 顶部的 `owner / repo / branch` 三个常量必须改成实际仓库，否则更新永远 404（App 静默降级，不影响使用）。

### 2.4 层 1 代码结构速查

| 文件 | 职责 |
|---|---|
| `lib/data/update_service.dart` | `checkAndApply()`：拉清单 → 比版本 → 下载 → SHA256 校验 → 写缓存；`silentInit()`：启动静默检查 |
| `lib/data/asset_crypto.dart` | `encCacheDir` 缓存目录开关；`loadEncryptedAsset()` 缓存优先、回退打包资产；密钥派生与解密 |
| `lib/main.dart` | `RootLoader.initState` 启动 3 秒后 `silentInit()` |
| `lib/pages/home_page.dart` | 「检查数据更新」按钮，调用后 SnackBar 提示结果 |
| `tool/encrypt_assets.dart` | 加密 + 生成密钥文件 + 生成发布产物（密钥复用） |
| `test/enc_cache_test.dart` | 验证缓存密文可解密、打包资产回退可用 |

---

## 三、App 整包更新（层 2）

### 3.1 原理

```
发布端                             用户端
─────────                       ─────────────────────────────────
flutter build apk               主页点「检查App更新」
   ↓                               ↓
GitHub Releases 打 Release          GET api.github.com/repos/.../releases/latest
   ├─ tag：v1.0.1（v+语义化版本）        ↓
   ├─ body：更新日志（可含 [force]）     解析 tag_name，与 pubspec version 对比
   └─ assets：上传 app-release.apk      ├─ 远端 ≤ 本地 或 已被忽略 → 「已是最新」
                                       └─ 远端 > 本地 → 弹更新窗（日志、忽略、立即更新）
                                             ↓ 下载 APK（进度条，临时目录）
                                             ↓ 调起系统安装器（MethodChannel → FileProvider）
                                             ↓ Android 8+ 未授权时先跳「未知应用」设置页
```

**要点：**

1. **自动检测时机**：冷启动（RootShell `initState`）延迟 5 秒静默检测一次，
   有新版才弹窗；从后台切回的热启动不会重复检测。手动入口仍在主页按钮。
2. **版本对比**：语义化比较（major.minor.patch），tag 统一 `v` 开头，比较前去掉前缀；`[force]` 标记使弹窗不可关闭、不能忽略。
3. **「忽略此版本」**：用 `shared_preferences` 存被忽略的 tag；强制更新无视忽略设置。
4. **安装流程**：APK 下载到应用临时目录 → `MainActivity.kt` 的 MethodChannel（`manual.turbid/install`）→ `FileProvider` 提供 URI → 系统安装器；需要 `REQUEST_INSTALL_PACKAGES` 权限与 `res/xml/file_paths.xml` 配置（均已在 Manifest 配好）。
5. **仅 Android**：本项目不走 App Store，无 iOS 跳转逻辑。
4. **仅 Android**：本项目不走 App Store，无 iOS 跳转逻辑。

### 3.2 发布流程

**第 1 步：改代码** → 修改 `pubspec.yaml` 的 `version: 1.0.1+2`（versionName+versionCode，versionCode 必须递增）。

**第 2 步：打 APK**

```bash
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

**第 3 步：打 Release**

1. 仓库 → Releases → Draft a new release；
2. Tag：`v1.0.1`（与 pubspec versionName 一致）；
3. 描述：更新日志；如需强更，在正文中加入 `[force]`；
4. Assets 上传 `app-release.apk`；
5. Publish release。

**第 4 步（用户端）：** 主页点「检查App更新」→ 提示新版本 → 下载安装。

**注意：** 层 2 发布的新 APK 会带来新密钥（如果 `asset_keys.dart` 被重新生成过）。发布前务必确认密钥文件自上一个发布版本以来未被重置，否则老用户装新版前的热更新会断档——正确顺序是：先发布数据更新（老 APK 能用），再发布新 APK。

### 3.3 层 2 代码结构速查

| 文件 | 职责 |
|---|---|
| `lib/update/update_manager.dart` | Releases API 请求、版本对比、忽略版本、APK 下载（进度回调）、MethodChannel 安装 |
| `lib/update/update_dialog.dart` | `checkAndShowUpdate()` 入口；更新弹窗与下载进度弹窗 |
| `android/.../MainActivity.kt` | `installApk` MethodChannel：未知来源授权引导 + FileProvider 调起安装 |
| `android/.../AndroidManifest.xml` | `REQUEST_INSTALL_PACKAGES` 权限、FileProvider 声明 |
| `android/.../res/xml/file_paths.xml` | FileProvider 路径配置 |

---

## 四、完整流程速查（改数据发版标准动作）

```bash
# ① 修改明文数据
vim assets/data/skills.json

# ② 检查 JSON 合法性（可选但建议）
for f in assets/data/*.json; do python3 -m json.tool "$f" > /dev/null && echo "OK $f"; done

# ③ 加密并生成发布产物（密钥自动复用，数据版本自动 +1）
dart run tool/encrypt_assets.dart

# ④ 本地自测
flutter test test/enc_cache_test.dart
flutter run   # 主页点「检查数据更新」验证（需先配置好仓库地址）

# ⑤ 提交代码
git add lib/data/asset_keys.dart assets/enc/ release/
git commit -m "数据更新 vX"
git push

# ⑥ 把 release/ 下的 remote-manifest.json 和 enc/ 上传到 GitHub 数据仓库根目录
#    （App 端下次启动即生效）

# —— 如需发新 APK ——
# ⑦ 改 pubspec.yaml version → flutter build apk --release
# ⑧ GitHub Releases 打 tag（v+版本号）、写日志、传 APK、Publish
```

## 五、发布前必做的配置与注意事项

1. **仓库地址（已配置）**：
   - `lib/data/update_service.dart` 与 `lib/update/update_manager.dart`
     均已指向 `https://github.com/Anights/Turbulent-times`；
   - 数据热更新读取 **ceshi 分支**（branch=ceshi），APK 发布走 Releases；
   - 数据仓库根目录（ceshi 分支）需存放
     `remote-manifest.json` + `enc/*.bin`；
   - 数据下载地址：`https://cdn.jsdelivr.net/gh/Anights/Turbulent-times@ceshi/...`，
     失败自动回退 `raw.githubusercontent.com/Anights/Turbulent-times/ceshi/...`。
2. **发布数据（改 JSON 后）**：
   改 `assets/data/*.json` → `dart run tool/encrypt_assets.dart` →
   把 `release/` 下的 `remote-manifest.json` + `enc/` 整体上传到 GitHub
   数据仓库根目录（可网页上传或 git push）。
3. **发布 App**：`flutter build apk --release` → GitHub 打 Release
   （tag 用 `v1.0.0` 格式，与 pubspec versionName 一致；上传 APK；
   更新日志正文中写 `[force]` 可强制更新）。
4. **签名依赖**：release 打包需要 `android/app/release-key.jks` 与
   `android/key.properties`（详见 RELEASE_BUILD.md）。keystore 丢失将
   永远无法对已上架应用发更新，务必备份。
5. **顺序约束**：如果新版 APK 换了密钥（`asset_keys.dart` 被重置），
   必须先发布数据更新（让旧 APK 能解密），再发布新 APK；
   正常情况下密钥复用，不存在此问题。
6. **release/ 是否入 git**：`release/` 是生成产物，提交与否均可；
   真正必须上传的是它**里面的内容**（remote-manifest.json + enc/）。

## 六、常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| 数据更新后启动白屏/数据错误页 | JSON 字段结构与解析代码不一致 | 检查 `app_data.dart` 的 `fromJson`；`dataErrors` 会列出具体文件与原因 |
| 用户始终收不到数据更新 | `update_service.dart` 里仓库地址仍是占位符；或 manifest 的 SHA256 与上传文件不一致 | 核对 owner/repo/branch；重新运行加密脚本并重传 |
| 解密全部失败、回退旧数据 | 密钥被重新生成过（asset_keys.dart 重置） | 恢复密钥或走层 2 重装；今后勿动 asset_keys.dart |
| 检查更新提示「网络不可用」 | GitHub API 限流（60 次/时/IP）或国内网络波动 | 数据更新有 jsDelivr 双源回退；App 更新检测稍后重试 |
| 下载完成但无法安装 | 未授予「安装未知应用」权限 | App 会自动跳系统设置页授权后重试 |
| 忽略版本后不再提示 | 正常行为；强更版本（`[force]`）不受影响 | 清除应用数据或等下一个 tag |
