import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Escolhe a fotografia de perfil no selector do sistema (sem licença de
/// armazenamento).
abstract interface class SeletorFotografia {
  /// O caminho da cópia guardada na pasta da app; `null` se voltou atrás.
  Future<String?> escolher();
}

/// O selector de fotografias do Android, pelo canal `dondza/ficheiros`
/// (`Fotografias.kt`): guarda uma cópia quadrada e pequena.
class SeletorFotografiaAndroid implements SeletorFotografia {
  const SeletorFotografiaAndroid();

  static const _canal = MethodChannel('dondza/ficheiros');

  @override
  Future<String?> escolher() => _canal.invokeMethod<String>('fotografia');
}

/// Para os testes: devolve [caminho] (ou nada, como quem volta atrás).
class SeletorFotografiaFalso implements SeletorFotografia {
  SeletorFotografiaFalso([this.caminho]);

  String? caminho;

  /// Quantas vezes se abriu o selector.
  var aberturas = 0;

  @override
  Future<String?> escolher() async {
    aberturas++;
    return caminho;
  }
}

final seletorFotografiaProvider = Provider<SeletorFotografia>(
  (_) => const SeletorFotografiaAndroid(),
);
