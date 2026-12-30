import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A versão instalada da app («1.0.0»), dita pelo Android (canal
/// `dondza/app` da `MainActivity`). `null` se não se souber: o ecrã não
/// mostra uma versão inventada.
final versaoAppProvider = FutureProvider<String?>((ref) async {
  try {
    return await const MethodChannel('dondza/app')
        .invokeMethod<String>('versao');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}, retry: (_, _) => null);
