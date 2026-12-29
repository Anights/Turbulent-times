import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'update_manager.dart';

/// 检查更新并在有新版本时弹出更新弹窗。
/// [manual] 为 true 时无新版本或网络失败给出提示；静默检查则不提示。
Future<void> checkAndShowUpdate(
  BuildContext context, {
  bool manual = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final (release, error) = await AppUpdateManager.fetchLatestDetailed();
  if (release == null) {
    if (manual) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error == 'missing'
              ? '仓库还没有发布任何 Release'
              : '网络不可用，检查更新失败'),
        ),
      );
    }
    return;
  }
  final local = (await PackageInfo.fromPlatform()).version;
  if (!await AppUpdateManager.isNewer(release, local) ||
      await AppUpdateManager.isIgnored(release)) {
    if (manual) {
      messenger.showSnackBar(
        SnackBar(content: Text('已是最新版本（${release.tagName}）')),
      );
    }
    return;
  }
  if (release.apkUrl == null) {
    if (manual) {
      messenger.showSnackBar(
        const SnackBar(content: Text('新版本尚未发布安装包，请稍后再试')),
      );
    }
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: !release.force,
    builder: (_) => _UpdateDialog(release: release),
  );
}

class _UpdateDialog extends StatelessWidget {
  final AppRelease release;

  const _UpdateDialog({required this.release});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !release.force,
      child: AlertDialog(
        title: Text('发现新版本 ${release.tagName}'),
        content: SingleChildScrollView(
          child: Text(
            release.body.isEmpty ? '发现新版本，是否更新？' : release.body.replaceAll('[force]', ''),
          ),
        ),
        actions: [
          if (!release.force)
            TextButton(
              onPressed: () async {
                await AppUpdateManager.ignore(release);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('忽略此版本'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('稍后'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => _DownloadDialog(release: release),
              );
            },
            child: const Text('立即更新'),
          ),
        ],
      ),
    );
  }
}

class _DownloadDialog extends StatefulWidget {
  final AppRelease release;

  const _DownloadDialog({required this.release});

  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<_DownloadDialog> {
  double? _progress;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final path = await AppUpdateManager.downloadApk(
      widget.release.apkUrl!,
      (received, total) {
        if (!mounted) return;
        setState(() {
          _progress = total > 0 ? received / total : null;
        });
      },
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    if (path == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('下载失败，请检查网络后重试')),
      );
      return;
    }
    final ok = await AppUpdateManager.installApk(path);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('无法启动安装，请授予安装未知应用权限')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return AlertDialog(
      title: const Text('正在下载更新'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 12),
          Text(progress == null ? '连接中…' : '${(progress * 100).toStringAsFixed(0)}%'),
        ],
      ),
    );
  }
}
