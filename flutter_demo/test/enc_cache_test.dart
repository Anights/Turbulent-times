import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:manual_turbid/data/asset_crypto.dart';

void main() {
  test('缓存目录密文可解密，且优先于打包资产', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final tmp = await Directory.systemTemp.createTemp('enc-cache');
    // 用 release/enc 里脚本刚生成的密文模拟热更新缓存
    final src = File('release/enc/skills.json.bin');
    if (!src.existsSync()) {
      fail('缺少 release/enc/skills.json.bin，请先运行加密脚本');
    }
    File('${tmp.path}/skills.json.bin').writeAsBytesSync(src.readAsBytesSync());
    encCacheDir = tmp.path;
    addTearDown(() {
      encCacheDir = null;
      tmp.deleteSync(recursive: true);
    });

    final raw = await loadEncryptedAsset('skills.json');
    expect(raw, isNotNull);
    expect(raw!.contains('"id"'), isTrue, reason: '解密结果应为明文 JSON');

    // 打包资产回退路径仍可用（未缓存文件走 assets/enc）
    final bundled = await loadEncryptedAsset('meta.json');
    expect(bundled, isNotNull);
    expect(bundled!.contains('title'), isTrue);
  });
}
