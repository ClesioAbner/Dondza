import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Partilha um texto noutra app (o código de uma sala, a própria app), pela
/// folha de partilha do sistema, e abre a página da app na loja. Sem licença
/// de contactos.
abstract interface class Partilha {
  /// A página da app na Play Store, para o texto de «Partilhar a app».
  static const linkLoja =
      'https://play.google.com/store/apps/details?id=mz.dondza.dondza';

  /// O convite para a app («Partilhar a app», «Convidar» um amigo).
  static const convite =
      'Estou a estudar com o Dondza. Experimenta também: $linkLoja';

  /// Abre o WhatsApp com [texto] se [noWhatsApp] e ele existir; senão, a
  /// folha de partilha do Android.
  Future<void> partilhar(String texto, {bool noWhatsApp = false});

  /// Abre a página da app na Play Store («Avaliar a app»).
  Future<void> abrirLoja();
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

  @override
  Future<void> abrirLoja() => _canal.invokeMethod<void>('loja');
}

/// Para os testes: guarda o que se partilhou e quantas vezes se abriu a loja.
class PartilhaFalsa implements Partilha {
  final partilhados = <({String texto, bool noWhatsApp})>[];
  var lojaAberta = 0;

  @override
  Future<void> partilhar(String texto, {bool noWhatsApp = false}) async =>
      partilhados.add((texto: texto, noWhatsApp: noWhatsApp));

  @override
  Future<void> abrirLoja() async => lojaAberta++;
}

final partilhaProvider = Provider<Partilha>((_) => const PartilhaAndroid());
