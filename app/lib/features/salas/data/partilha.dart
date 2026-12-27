import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Partilha um texto noutra app (o código da sala), pela folha de partilha
/// do sistema. Sem licença de contactos.
abstract interface class Partilha {
  /// Abre o WhatsApp com [texto] se [noWhatsApp] e ele existir; senão, a
  /// folha de partilha do Android.
  Future<void> partilhar(String texto, {bool noWhatsApp = false});
}

/// A partilha do Android, pelo canal `dondza/partilhar` (`MainActivity.kt`).
class PartilhaAndroid implements Partilha {
  const PartilhaAndroid();

  static const _canal = MethodChannel('dondza/partilhar');

  @override
  Future<void> partilhar(String texto, {bool noWhatsApp = false}) =>
      _canal.invokeMethod<void>('partilhar', {
        'texto': texto,
        'pacote': noWhatsApp ? 'com.whatsapp' : null,
      });
}

/// Para os testes: guarda o que se partilhou.
class PartilhaFalsa implements Partilha {
  final partilhados = <({String texto, bool noWhatsApp})>[];

  @override
  Future<void> partilhar(String texto, {bool noWhatsApp = false}) async =>
      partilhados.add((texto: texto, noWhatsApp: noWhatsApp));
}

final partilhaProvider = Provider<Partilha>((_) => const PartilhaAndroid());
