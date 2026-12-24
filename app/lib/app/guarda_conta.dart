import 'rotas.dart';

/// Login obrigatório (regras do fluxo): sem sessão, a app mostra só a
/// entrada e o registo; com sessão, a capa, a apresentação e o login deixam
/// de aparecer.
abstract final class GuardaConta {
  /// O que se pode abrir sem sessão: a entrada, entrar, o registo até ao
  /// APreparar (é aí que a conta é criada) e o aviso de conta apagada.
  static const semConta = {
    Rotas.splash,
    Rotas.capa,
    Rotas.login,
    Rotas.numero,
    Rotas.codigo,
    Rotas.criarPerfil,
    Rotas.objectivo,
    Rotas.dados,
    Rotas.aPreparar,
    Rotas.contaApagada,
    Rotas.amostra,
  };

  /// Ecrãs de entrar: quem já tem sessão salta-os e vai para o Início.
  static const soSemConta = {
    Rotas.capa,
    Rotas.login,
    Rotas.numero,
    Rotas.codigo,
  };

  static bool _apresentacao(String path) => path.startsWith('/apresentacao/');

  /// Para onde mandar quem abre [path], ou `null` para deixar abrir.
  static String? redirect({required bool signedIn, required String path}) {
    final entrada = _apresentacao(path);
    if (!signedIn && !entrada && !semConta.contains(path)) return Rotas.capa;
    if (signedIn && (entrada || soSemConta.contains(path))) return Rotas.inicio;
    return null;
  }
}
