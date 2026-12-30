import 'package:flutter/services.dart';

/// Os ficheiros da app, mas com tudo por rever (`"revisto": false`): para
/// provar que a versão da loja esconde o que um professor ainda não reviu.
class PacotePorRever extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      (await rootBundle.loadString(
        key,
        cache: cache,
      )).replaceAll(RegExp(r'"revisto":\s*true'), '"revisto": false');
}
