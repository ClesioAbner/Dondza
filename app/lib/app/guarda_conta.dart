import 'rotas.dart';

/// Só joga quem tem conta. Sem sessão, a app mostra apenas a capa e o
/// caminho para entrar; com sessão, a capa e o login deixam de aparecer.
abstract final class GuardaConta {
  /// O que se pode abrir sem sessão: o splash, a capa, entrar (número e
  /// código), o nome e a meta de uma conta nova, e o aviso de conta apagada.
  static const semConta = {
    Rotas.splash,
    Rotas.entrada,
    Rotas.entrar,
    Rotas.entrarNumero,
    Rotas.entrarCodigo,
    Rotas.nome,
    Rotas.meta,
    Rotas.contaApagada,
    Rotas.amostra,
  };

  /// Ecrãs de entrar: quem já tem sessão salta-os e vai para a trilha.
  static const soSemConta = {
    Rotas.entrada,
    Rotas.entrar,
    Rotas.entrarNumero,
    Rotas.entrarCodigo,
  };

  /// Para onde mandar quem abre [path], ou `null` para deixar abrir.
  static String? redirect({required bool signedIn, required String path}) {
    if (!signedIn && !semConta.contains(path)) return Rotas.entrada;
    if (signedIn && soSemConta.contains(path)) return Rotas.trilha;
    return null;
  }
}
