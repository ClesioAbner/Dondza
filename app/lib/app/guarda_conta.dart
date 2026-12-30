import 'rotas.dart';

/// Login obrigatório (regras do fluxo): sem sessão, a app mostra só a
/// entrada e o registo; com sessão, a capa e o login deixam de aparecer.
abstract final class GuardaConta {
  /// O que se pode abrir sem sessão: a entrada, entrar, o Nome (é aí que a
  /// conta é criada) e os textos legais (todos os de [Rotas.pastaLegal]).
  static const semConta = {
    Rotas.raiz,
    Rotas.capa,
    Rotas.email,
    Rotas.codigo,
    Rotas.nome,
    Rotas.termos,
    Rotas.politicaPrivacidade,
  };

  /// Ecrãs de entrar: quem já tem sessão salta-os e vai para o Início.
  static const soSemConta = {Rotas.capa, Rotas.email, Rotas.codigo};

  /// Para onde mandar quem abre [caminho], ou `null` para deixar abrir.
  static String? destino({required bool entrou, required String caminho}) {
    final aberto =
        semConta.contains(caminho) || caminho.startsWith(Rotas.pastaLegal);
    if (!entrou && !aberto) return Rotas.capa;
    if (entrou && soSemConta.contains(caminho)) return Rotas.inicio;
    return null;
  }
}
