import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A versão instalada da app («1.0.0»), dita pelo Android (canal
/// `dondza/app` da `MainActivity`). `null` se não se souber: o ecrã não
/// mostra uma versão inventada.
final versaoAppProvider = FutureProvider<String?>(
  (ref) => _perguntar<String>('versao'),
  retry: (_, _) => null,
);

/// O número da versão instalada (o `+número` do pubspec), para comparar
/// com o `estado.json`. `null` se não se souber: não há aviso de versão.
final numeroVersaoProvider = FutureProvider<int?>(
  (ref) => _perguntar<int>('numeroVersao'),
  retry: (_, _) => null,
);

/// O modelo do telemóvel («Samsung SM-A145F»), para o e-mail de «Escreve-nos».
final modeloTelemovelProvider = FutureProvider<String?>(
  (ref) => _perguntar<String>('modelo'),
  retry: (_, _) => null,
);

Future<T?> _perguntar<T>(String metodo) async {
  try {
    return await const MethodChannel('dondza/app').invokeMethod<T>(metodo);
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
