# ToDone.md — 暂时隐藏的功能与恢复方法

记录被隐藏但**逻辑保留**的功能，需要时按说明恢复。

## 1. 主页「检查数据更新」入口（已隐藏）

- 位置：`lib/pages/home_page.dart`（主页标题行右侧的按钮组）
- 隐藏内容：`检查数据更新` OutlinedButton（已注释，约在 252 行附近）
- 保留的逻辑：`_checkUpdate()` 方法（调用 `DataUpdateService.checkAndApply()`）、
  `_checking` / `_syncStatus` 状态变量，以及启动时静默检查
  （`lib/main.dart` 中 `DataUpdateService.silentInit()`，不受影响）
- **恢复方法**：在 home_page.dart 中搜索 `数据更新入口暂时隐藏`，
  取消该按钮代码块的注释即可；若同时要显示状态小字，见下条。

## 2. 主页「数据已是最新」状态小字（已隐藏）

- 位置：`lib/pages/home_page.dart`（副标题行右侧的 `_syncStatus` Text）
- 隐藏内容：显示 `_syncStatus` 的 Text（已注释，约在 285 行附近）
- 保留的逻辑：`_checkUpdate()` 内对 `_syncStatus` 的赋值不变
- **恢复方法**：搜索 `数据更新状态小字暂时隐藏`，取消 Text 注释。

## 3. 数据热更新静默检查（已禁用，2026-12-29）

- 位置：`lib/main.dart` 的 `RootLoader.initState`
- 禁用内容：启动 3 秒后调用 `DataUpdateService.silentInit()` 的自动检查，
  以及 `import 'data/update_service.dart'` 导入（均已注释）
- 保留的逻辑：`lib/data/update_service.dart` 服务本身、
  `lib/data/asset_crypto.dart` 的缓存解密优先逻辑均未删除；
  `asset_crypto.dart` 的 `encCacheDir` 不再被赋值，数据始终从打包资产读取
- **恢复方法**：在 main.dart 中搜索 `数据热更新暂时禁用`，
  取消 import 与 initState 内静默检查两处注释即可。
- 注意：重新启用后，之前发布到 ceshi 分支的数据（版本 9）会立即生效；
  发布数据流程见 `UPDATE_WORKFLOW.md`。

## 4. 更新弹窗的更新内容提示（已隐藏，2026-12-29）

- 位置：`lib/update/update_dialog.dart` 的 `_UpdateDialog.build`
- 隐藏内容：弹窗正文中的 Release 更新日志
  （`release.body.replaceAll('[force]', '')`，已注释）
- 保留的逻辑：`AppRelease.body` 字段与解析不变，`[force]` 强更标记仍生效；
  body 为空时显示「发现新版本，是否更新？」
- **恢复方法**：在 update_dialog.dart 中搜索 `更新内容（Release 日志）暂时隐藏`，
  取消该行注释。

## 5. 忽略版本功能（已删除，2026-12-29）

- 位置：`lib/update/update_manager.dart`
- 删除内容：`isIgnored()`、`ignore()` 方法与 `update_ignored_tag`
  shared_preferences 存储；弹窗中的「忽略此版本」按钮一并删除；
  检测流程不再检查忽略记录
- **恢复方法**：在 update_manager.dart 中重新实现忽略逻辑（存 tag 到
  shared_preferences，检测时比对），并在 update_dialog.dart 的 actions
  中加回「忽略此版本」按钮（可参考 git 历史）。

## 6. 相关说明

- 数据热更新本身仍在工作：启动 3 秒后静默检查并下载新版数据，
  重启 App 生效；只是用户看不到入口和状态。
- 手动触发的替代方式（调试用）：临时取消注释按钮，或调用
  `DataUpdateService.checkAndApply()`。
- 发布数据流程不变，见 `UPDATE_WORKFLOW.md` 与 `RELEASE_BUILD.md`。
- 配置背景：数据热更新指向 `github.com/Anights/Turbulent-times` 的
  **ceshi 分支**（`lib/data/update_service.dart`）。
