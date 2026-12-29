import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'asset_keys.dart';

/// 资产解密与完整性校验。
/// 密钥由 asset_keys.dart 中的三段常量与代码内字符串派生，不以明文出现。

const _secret = '$s0$s1';

final _algo = AesGcm.with256bits();

/// 热更新数据缓存目录；由 DataUpdateService 初始化，
/// 非空且存在对应文件时优先于打包资产。
/// 缓存文件不解 HMAC 清单，直接用内置密钥解密：
/// AES-GCM 自带完整性认证，解密失败则回退打包资产。
String? encCacheDir;

Uint8List _xor(Uint8List a, Uint8List b) {
  final out = Uint8List(a.length);
  for (var i = 0; i < a.length; i++) {
    out[i] = a[i] ^ b[i];
  }
  return out;
}

Future<Uint8List> _deriveKey() async {
  final mixed = Uint8List.fromList(
    _xor(_xor(Uint8List.fromList(k0), Uint8List.fromList(k1)),
            Uint8List.fromList(k2)) +
        utf8.encode(_secret),
  );
  final digest = await Sha256().hash(mixed);
  return Uint8List.fromList(digest.bytes);
}

Future<Uint8List> _hmacKey(Uint8List k, String salt) async {
  final digest = await Sha256().hash(k + utf8.encode(salt));
  return Uint8List.fromList(digest.bytes);
}

Future<Uint8List> _hmac(Uint8List key, Uint8List data) async {
  final mac = await Hmac.sha256().calculateMac(
    data,
    secretKey: SecretKey(key),
  );
  return Uint8List.fromList(mac.bytes);
}

Future<Uint8List> _decrypt(Uint8List key, Uint8List bin) async {
  final box = SecretBox.fromConcatenation(
    bin,
    nonceLength: 12,
    macLength: 16,
  );
  final clear = await _algo.decrypt(box, secretKey: SecretKey(key));
  return Uint8List.fromList(clear);
}

/// manifest.bin 解出的 {文件名: 密文 HMAC hex}。
Map<String, String>? _manifestCache;

Future<Map<String, String>?> loadManifest() async {
  if (_manifestCache != null) return _manifestCache;
  try {
    final key = await _deriveKey();
    final kManifest = await _hmacKey(key, 'manifest-mac');
    final bin = (await rootBundle.load('assets/enc/manifest.bin'))
        .buffer
        .asUint8List();
    final actual = _hex(await _hmac(kManifest, bin));
    if (actual != manifestHmacHex) return null;
    final json = utf8.decode(await _decrypt(key, bin));
    return _manifestCache = (jsonDecode(json) as Map).cast<String, String>();
  } catch (_) {
    return null;
  }
}

/// 读取并解密单个加密资产。
/// 返回 null 表示文件缺失、清单被篡改或该文件不在清单中（完整性校验失败）。
Future<String?> loadEncryptedAsset(String name) async {
  try {
    final dir = encCacheDir;
    if (dir != null) {
      final cached = await _tryDecryptCached(dir, name);
      if (cached != null) return cached;
    }
    final manifest = await loadManifest();
    if (manifest == null) return null;
    final bin = (await rootBundle.load('assets/enc/$name.bin'))
        .buffer
        .asUint8List();
    final expected = manifest[name];
    if (expected == null) return null;
    final key = await _deriveKey();
    final kAsset = await _hmacKey(key, 'asset-mac');
    final actual = _hex(await _hmac(kAsset, bin));
    if (actual != expected) return null;
    return utf8.decode(await _decrypt(key, bin));
  } catch (_) {
    return null;
  }
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Future<String?> _tryDecryptCached(String dir, String name) async {
  try {
    final f = File('$dir/$name.bin');
    if (!f.existsSync()) return null;
    final key = await _deriveKey();
    final clear = await _decrypt(key, f.readAsBytesSync());
    return utf8.decode(clear);
  } catch (_) {
    return null;
  }
}
