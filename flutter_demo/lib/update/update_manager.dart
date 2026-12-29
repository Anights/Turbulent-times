import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App 整包更新：以 GitHub Releases 作为更新源。
/// 检测新版本（语义化版本对比）、下载 APK 并调起安装。
class AppUpdateManager {
  static const owner = 'Anights';
  static const repo = 'Turbulent-times';

  static const _ignoreKey = 'update_ignored_tag';
  static const _timeout = Duration(seconds: 10);

  static const _apiUrl =
      'https://api.github.com/repos/$owner/$repo/releases/latest';

  /// 拉取最新 Release。返回 [AppRelease?，错误码?]：
  /// 错误码 'missing' 表示仓库还没有任何 Release，null 表示网络故障。
  static Future<(AppRelease?, String?)> fetchLatestDetailed() async {
    final (status, body) = await _getBytesWithStatus(_apiUrl, headers: {
      'Accept': 'application/vnd.github+json',
      'User-Agent': 'manual_turbid',
    });
    if (status == 404) return (null, 'missing');
    if (body == null) return (null, null);
    try {
      return (
        AppRelease.fromJson(
            jsonDecode(utf8.decode(body)) as Map<String, dynamic>),
        null,
      );
    } catch (_) {
      return (null, null);
    }
  }

  /// 远端版本是否比本地新。本地版本取 pubspec version。
  static Future<bool> isNewer(AppRelease release, String localVersion) async =>
      _compareVersion(release.version, localVersion) > 0;

  /// 用户是否选择过忽略该版本。强制更新（body 含 [force]）忽略此设置。
  static Future<bool> isIgnored(AppRelease release) async {
    if (release.force) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_ignoreKey) == release.tagName;
  }

  static Future<void> ignore(AppRelease release) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ignoreKey, release.tagName);
  }

  /// 下载 Release 中第一个 .apk 资产到临时目录，返回本地路径。
  static Future<String?> downloadApk(
    String url,
    void Function(int received, int total)? onProgress,
  ) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = _timeout;
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close().timeout(_timeout);
      if (res.statusCode != 200) {
        await res.drain<void>();
        client.close();
        return null;
      }
      final total = res.contentLength;
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/app-update.apk';
      final sink = File(savePath).openWrite();
      var received = 0;
      try {
        await for (final chunk in res) {
          received += chunk.length;
          sink.add(chunk);
          if (total > 0) onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
        client.close();
      }
      if (total > 0 && received != total) return null;
      return savePath;
    } catch (_) {
      return null;
    }
  }

  /// 调起系统安装器安装已下载的 APK（原生 MethodChannel 实现）。
  static Future<bool> installApk(String path) async {
    const channel = MethodChannel('manual.turbid/install');
    try {
      return await channel.invokeMethod<bool>('installApk', path) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<(int?, Uint8List?)> _getBytesWithStatus(String url,
      {Map<String, String> headers = const {}}) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = _timeout;
      final req = await client.getUrl(Uri.parse(url));
      headers.forEach(req.headers.set);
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

  /// 语义化版本比较：v1 大于 v2 返回 1，小于返回 -1，相等返回 0。
  static int _compareVersion(String a, String b) {
    final pa = _parts(a);
    final pb = _parts(b);
    for (var i = 0; i < pa.length || i < pb.length; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  static List<int> _parts(String v) => v
      .replaceFirst(RegExp(r'^v'), '')
      .split(RegExp(r'[.+-]'))
      .map((s) => int.tryParse(s) ?? 0)
      .toList();
}

class AppRelease {
  final String tagName;
  final String name;
  final String body;
  final String? apkUrl;

  /// 更新日志中含 [force] 标记时为强制更新。
  final bool force;

  const AppRelease({
    required this.tagName,
    required this.name,
    required this.body,
    required this.apkUrl,
    required this.force,
  });

  factory AppRelease.fromJson(Map<String, dynamic> json) {
    final assets = (json['assets'] as List? ?? const []);
    String? apk;
    for (final a in assets) {
      final name = (a as Map)['name'] as String? ?? '';
      if (name.toLowerCase().endsWith('.apk')) {
        apk = a['browser_download_url'] as String?;
        break;
      }
    }
    final body = json['body'] as String? ?? '';
    return AppRelease(
      tagName: json['tag_name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      body: body,
      apkUrl: apk,
      force: body.contains('[force]'),
    );
  }

  String get version => tagName.replaceFirst(RegExp(r'^v'), '');
}
