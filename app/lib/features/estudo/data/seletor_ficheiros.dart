import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/documento.dart';

/// Abre o selector de ficheiros do sistema (regras do fluxo: sem licença
/// de armazenamento). Só se vê o ficheiro que o aluno escolher.
abstract interface class SeletorFicheiros {
  /// O ficheiro escolhido; `null` se o aluno voltou atrás.
  Future<FicheiroEscolhido?> escolher();
}

/// O selector do Android, pelo canal `dondza/ficheiros` (`MainActivity.kt`).
/// O Android só lê ficheiros até [LimitesDocumento.bytes].
class SeletorFicheirosAndroid implements SeletorFicheiros {
  const SeletorFicheirosAndroid();

  static const _canal = MethodChannel('dondza/ficheiros');

  @override
  Future<FicheiroEscolhido?> escolher() async {
    final resposta = await _canal.invokeMapMethod<String, Object?>('escolher', {
      'limite': LimitesDocumento.bytes,
    });
    if (resposta == null) return null;
    return FicheiroEscolhido(
      nome: resposta['nome'] as String? ?? '',
      tamanho: resposta['tamanho'] as int? ?? 0,
      bytes: resposta['bytes'] as Uint8List?,
    );
  }
}

/// Para os testes: devolve [ficheiro] (ou nada, como quem volta atrás).
class SeletorFicheirosFalso implements SeletorFicheiros {
  SeletorFicheirosFalso([this.ficheiro]);

  FicheiroEscolhido? ficheiro;

  /// Quantas vezes se abriu o selector.
  var aberturas = 0;

  @override
  Future<FicheiroEscolhido?> escolher() async {
    aberturas++;
    return ficheiro;
  }
}

final seletorFicheirosProvider = Provider<SeletorFicheiros>(
  (_) => const SeletorFicheirosAndroid(),
);
