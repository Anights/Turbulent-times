import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'asset_crypto.dart';

/// 数据热更新：从 GitHub 数据仓库拉取远端清单，比对数据版本号，
/// 下载增量密文并做 SHA256 校验，写入本地缓存目录。
/// 之后 asset_crypto 优先从缓存解密，失败自动回退打包资产。
/// 网络失败静默降级，App 始终可用。
class DataUpdateService {
  static const owner = 'Anights';
  static const repo = 'Turbulent-times';
  static const branch = 'ceshi';

  static const _versionKey = 'data_version';
  static const _timeout = Duration(seconds: 8);

  static String _jsDelivr(String path) =>
      'https://cdn.jsdelivr.net/gh/$owner/$repo@$branch/$path';

  static String _raw(String path) =>
      'https://raw.githubusercontent.com/$owner/$repo/$branch/$path';

  /// 数据更新结果。
  /// [updated] true 表示已下载新版数据并启用缓存，重启后生效。
  /// [message] 面向用户的中文提示。
  static Future<(bool updated, String message)> checkAndApply() async {
    try {
      final dir = await _cacheDir();
      if (dir == null) return (false, '本地存储不可用');
      final prefs = await SharedPreferences.getInstance();
      final fetched = await _fetchRemoteManifest();
      if (fetched == null) {
        return (false, '网络不可用，检查更新失败');
      }
      if (fetched.missing) {
        return (false, '远端更新清单不存在，请先发布数据到 $branch 分支');
      }
      final remote = fetched.manifest!;
      final localVersion = prefs.getInt(_versionKey) ?? 0;
      if (remote.version <= localVersion) {
        if (localVersion > 0) encCacheDir = dir;
        return (false, '数据已是最新（版本 $localVersion）');
      }

      var changed = 0;
      for (final entry in remote.files.entries) {
        final f = File('$dir/${entry.key}');
        if (f.existsSync() && _sha256Hex(f.readAsBytesSync()) == entry.value) {
          continue;
        }
        final bytes = await _download(_jsDelivr('enc/${entry.key}')) ??
            await _download(_raw('enc/${entry.key}'));
        if (bytes == null) return (false, '下载 ${entry.key} 失败');
        if (_sha256Hex(bytes) != entry.value) {
          return (false, '${entry.key} 校验失败，已放弃本次更新');
        }
        f.writeAsBytesSync(bytes);
        changed++;
      }
      await prefs.setInt(_versionKey, remote.version);
      encCacheDir = dir;
      return (true, '已更新到数据版本 ${remote.version}（$changed 个文件），重启应用生效');
    } catch (_) {
      return (false, '检查更新失败');
    }
  }

  /// 启动时静默检查，初始化缓存目录；不打扰用户。
  static Future<void> silentInit() async {
    try {
      final dir = await _cacheDir();
      if (dir == null) return;
      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getInt(_versionKey) ?? 0) > 0) encCacheDir = dir;
      await checkAndApply();
    } catch (_) {}
  }

  static Future<String?> _cacheDir() async {
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/enc');
      dir.createSync(recursive: true);
      return dir.path;
    } catch (_) {
      return null;
    }
  }

  static Future<_RemoteFetch?> _fetchRemoteManifest() async {
    var saw404 = false;
    for (final url in [
      _jsDelivr('remote-manifest.json'),
      _raw('remote-manifest.json'),
    ]) {
      final (status, body) = await _downloadWithStatus(url);
      if (status == 404) {
        saw404 = true;
        continue;
      }
      if (body == null) continue;
      try {
        final json = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
        final version = json['version'];
        final files = json['files'];
        if (version is! int || files is! Map) return const _RemoteFetch();
        final hashes = <String, String>{};
        for (final e in files.entries) {
          final v = e.value;
          if (e.key is! String || v is! String || v.length != 64) {
            return const _RemoteFetch();
          }
          hashes[e.key as String] = v;
        }
        return _RemoteFetch(
            manifest: _RemoteManifest(version, hashes));
      } catch (_) {
        return const _RemoteFetch();
      }
    }
    // 两个源都返回 404：清单尚未发布；其余视为网络故障
    return saw404 ? const _RemoteFetch(missing: true) : null;
  }

  static Future<(int?, Uint8List?)> _downloadWithStatus(String url) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = _timeout;
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close().timeout(_timeout);
      final status = res.statusCode;
      if (status != 200) {
        await res.drain<void>();
        client.close();
        return (status, null);
      }
      final builder = BytesBuilder();
      await for (final chunk in res) {
        builder.add(chunk);
      }
      client.close();
      return (status, builder.takeBytes());
    } catch (_) {
      return (null, null);
    }
  }

  static Future<Uint8List?> _download(String url) async {
    return (await _downloadWithStatus(url)).$2;
  }

  static String _sha256Hex(List<int> bytes) =>
      sha256.convert(bytes).toString();
}

class _RemoteManifest {
  final int version;
  final Map<String, String> files;
  const _RemoteManifest(this.version, this.files);
}

/// 远端清单拉取结果：manifest 为空且 missing 为 true 表示清单尚未发布。
class _RemoteFetch {
  final _RemoteManifest? manifest;
  final bool missing;
  const _RemoteFetch({this.manifest, this.missing = false});
}
