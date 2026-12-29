import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Escolhe a fotografia de perfil no seletor do sistema (sem licença de
/// armazenamento).
abstract interface class SeletorFotografia {
  /// O caminho da cópia guardada na pasta da app; `null` se voltou atrás.
  /// A cópia antiga fica: só se apaga com [apagar], depois de guardar.
  Future<String?> escolher();

  /// Apaga uma cópia que já não serve. Nunca lança.
  Future<void> apagar(String caminho);
}

/// O seletor de fotografias do Android, pelo canal `dondza/ficheiros`
/// (`Fotografias.kt`): guarda uma cópia quadrada e pequena.
class SeletorFotografiaAndroid implements SeletorFotografia {
  const SeletorFotografiaAndroid();

  static const _canal = MethodChannel('dondza/ficheiros');

  @override
  Future<String?> escolher() => _canal.invokeMethod<String>('fotografia');

  @override
  Future<void> apagar(String caminho) async {
    try {
      await File(caminho).delete();
    } on FileSystemException catch (erro) {
      debugPrint('Fotografia por apagar: $erro');
    }
  }
}

/// Para os testes: devolve [caminho] (ou nada, como quem volta atrás).
class SeletorFotografiaFalso implements SeletorFotografia {
  SeletorFotografiaFalso([this.caminho]);

  String? caminho;

  /// Quantas vezes se abriu o seletor.
  var aberturas = 0;

  /// As cópias apagadas.
  final apagadas = <String>[];

  @override
  Future<String?> escolher() async {
    aberturas++;
    return caminho;
  }

  @override
  Future<void> apagar(String caminho) async => apagadas.add(caminho);
}

final seletorFotografiaProvider = Provider<SeletorFotografia>(
  (_) => const SeletorFotografiaAndroid(),
);
