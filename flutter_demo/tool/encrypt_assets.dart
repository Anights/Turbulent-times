import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// 将 assets/data/*.json 加密为 assets/enc/*.bin，并生成密钥文件 lib/data/asset_keys.dart。
/// 用户编辑明文 JSON 后重新运行：dart run tool/encrypt_assets.dart
///
/// 密文格式：[12 字节 nonce][AES-256-GCM 密文][16 字节 tag]
/// manifest.bin：同样格式，内容为 {文件名: HMAC-SHA256(密文)} 的 JSON，
/// 其整体 HMAC 以常量形式写入 asset_keys.dart，运行时比对，防止整个清单被替换。
/// 数据密钥在代码中拆为三段，与代码内字符串混合 SHA-256 派生，不出现明文密钥。
///
/// 密钥复用：若 lib/data/asset_keys.dart 已存在则沿用其中的 k0/k1/k2，
/// 保证热更新下发的密文能被已安装的旧版本 APK 解密；仅在首次运行时生成新密钥。
/// 同时生成 release/remote-manifest.json（数据版本号 + 各密文 SHA256），
/// 与 enc/*.bin 一起上传到 GitHub 数据仓库供 App 热更新比对下载。

const sourceDir = 'assets/data';
const targetDir = 'assets/enc';
const keysFile = 'lib/data/asset_keys.dart';

const _secret = 'JH-MANUAL-ASSET-SEED-7f3c';

final _algo = AesGcm.with256bits();
final _rand = Random.secure();

Uint8List _randomBytes(int n) =>
    Uint8List.fromList(List.generate(n, (_) => _rand.nextInt(256)));

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List _xor(Uint8List a, Uint8List b) {
  final out = Uint8List(a.length);
  for (var i = 0; i < a.length; i++) {
    out[i] = a[i] ^ b[i];
  }
  return out;
}

Future<Uint8List> _deriveKey(
  Uint8List p0,
  Uint8List p1,
  Uint8List p2,
  String secret,
) async {
  final mixed = Uint8List.fromList(
    _xor(_xor(p0, p1), p2) + utf8.encode(secret),
  );
  final digest = await Sha256().hash(mixed);
  return Uint8List.fromList(digest.bytes);
}

Future<Uint8List> _hmacKey(Uint8List k, String salt) async {
  final digest = await Sha256().hash(k + utf8.encode(salt));
  return Uint8List.fromList(digest.bytes);
}

Future<Uint8List> _hmac(
  Uint8List key,
  Uint8List data,
) async {
  final mac = await Hmac.sha256().calculateMac(
    data,
    secretKey: SecretKey(key),
  );
  return Uint8List.fromList(mac.bytes);
}

Future<Uint8List> _encrypt(Uint8List key, Uint8List plain) async {
  final nonce = _randomBytes(12);
  final box = await _algo.encrypt(
    plain,
    secretKey: SecretKey(key),
    nonce: nonce,
  );
  return Uint8List.fromList(nonce + box.cipherText + box.mac.bytes);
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

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Future<void> main() async {
  final src = Directory(sourceDir);
  if (!src.existsSync()) {
    stderr.writeln('找不到 $sourceDir');
    exit(1);
  }
  final files =
      src.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (files.isEmpty) {
    stderr.writeln('$sourceDir 下没有 JSON 文件');
    exit(1);
  }

  final p0 = _randomBytes(32);
  final p1 = _randomBytes(32);
  final p2 = _randomBytes(32);
  final reused = _loadExistingKeys();
  if (reused != null) {
    p0.setAll(0, reused.$1);
    p1.setAll(0, reused.$2);
    p2.setAll(0, reused.$3);
    stdout.writeln('沿用已有密钥（保证旧版本 APK 可解密热更新数据）');
  }
  final key = await _deriveKey(p0, p1, p2, _secret);
  final kAsset = await _hmacKey(key, 'asset-mac');
  final kManifest = await _hmacKey(key, 'manifest-mac');

  Directory(targetDir).createSync(recursive: true);
  // 清掉旧的加密产物，避免留下已删除文件的残留密文
  for (final old in Directory(targetDir).listSync()) {
    if (old is File) old.deleteSync();
  }

  final manifest = <String, String>{};
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final bin = await _encrypt(key, f.readAsBytesSync());
    final out = File('$targetDir/$name.bin');
    out.writeAsBytesSync(bin);
    manifest[name] = _hex(await _hmac(kAsset, bin));
    stdout.writeln('加密 $name -> ${out.path}（${bin.length} 字节）');
  }

  final manifestJson = utf8.encode(jsonEncode(manifest));
  final manifestBin = await _encrypt(key, manifestJson);
  final manifestPath = File('$targetDir/manifest.bin');
  manifestPath.writeAsBytesSync(manifestBin);
  final manifestHmac = _hex(await _hmac(kManifest, manifestBin));
  stdout.writeln('生成 ${manifestPath.path}（${manifestBin.length} 字节）');

  // 回读验证：逐文件解密比对，确保运行时可还原
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final bin = File('$targetDir/$name.bin').readAsBytesSync();
    final clear = await _decrypt(key, bin);
    if (!_same(clear, f.readAsBytesSync())) {
      stderr.writeln('回读验证失败：$name');
      exit(1);
    }
  }
  final manifestClear = await _decrypt(key, manifestBin);
  if (!_same(manifestClear, manifestJson)) {
    stderr.writeln('回读验证失败：manifest');
    exit(1);
  }
  stdout.writeln('回读验证通过');

  final secretHalf = _secret.length ~/ 2;
  final code = '''
// 由 tool/encrypt_assets.dart 自动生成，勿手改。
// 每次运行加密脚本都会重新生成；改 JSON 后需重跑脚本。

// ignore_for_file: non_constant_identifier_names

const k0 = <int>[${p0.join(', ')}];

const k1 = <int>[${p1.join(', ')}];

const k2 = <int>[${p2.join(', ')}];

const s0 = '${_secret.substring(0, secretHalf)}';

const s1 = '${_secret.substring(secretHalf)}';

const manifestHmacHex = '$manifestHmac';
''';
  File(keysFile).writeAsStringSync(code);
  stdout.writeln('生成 $keysFile');

  await _writeRemoteManifest(files, targetDir);
  stdout.writeln('共 ${files.length} 个文件，密钥与清单 HMAC 已写入代码');
}

/// 从已有 asset_keys.dart 中解析 k0/k1/k2，不存在或解析失败返回 null。
(List<int>, List<int>, List<int>)? _loadExistingKeys() {
  final f = File(keysFile);
  if (!f.existsSync()) return null;
  final src = f.readAsStringSync();
  List<int>? pick(String name) {
    final prefix = '$name = <int>[';
    final start = src.indexOf(prefix);
    if (start < 0) return null;
    final end = src.indexOf('];', start);
    if (end < 0) return null;
    final nums = src
        .substring(start + prefix.length, end)
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .toList();
    if (nums.any((n) => n == null)) return null;
    return nums.cast<int>();
  }

  final a = pick('k0');
  final b = pick('k1');
  final c = pick('k2');
  if (a == null || b == null || c == null) return null;
  return (a, b, c);
}

/// 生成 release/remote-manifest.json 与 release/enc/*.bin，
/// 内容整体上传到 GitHub 数据仓库根目录。
Future<void> _writeRemoteManifest(List<File> files, String encDir) async {
  final prev = File('release/remote-manifest.json');
  var version = 1;
  if (prev.existsSync()) {
    try {
      version = (jsonDecode(prev.readAsStringSync()) as Map)['version'] as int;
    } catch (_) {
      version = 1;
    }
  }
  final remote = Directory('release/enc');
  if (remote.existsSync()) remote.deleteSync(recursive: true);
  remote.createSync(recursive: true);
  final hashes = <String, String>{};
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final src = File('$encDir/$name.bin');
    final bytes = src.readAsBytesSync();
    File('release/enc/$name.bin').writeAsBytesSync(bytes);
    hashes[name] = _hex(await Sha256().hash(bytes).then((d) => d.bytes));
  }
  final out = {
    'version': version + 1,
    'files': hashes,
  };
  prev.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));
  stdout.writeln('生成 ${prev.path}（数据版本 ${version + 1}）');
}
