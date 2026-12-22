/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã.
abstract final class AppRoutes {
  // Primeira vez
  static const splash = '/'; // A00
  static const entrada = '/entrada'; // A06
  static const categorias = '/categorias'; // J02
  static const guardar = '/guardar'; // H42

  // Lição (ecrã inteiro, sem barra inferior)
  static const pergunta = '/licao/pergunta'; // B10
  static const certo = '/licao/certo'; // B11
  static const errado = '/licao/errado'; // B12
  static const resultado = '/licao/resultado'; // B13
  static const verdadeiroFalso = '/licao/verdadeiro-falso'; // B14
  static const completar = '/licao/completar'; // B15
  static const semVidas = '/sem-vidas'; // X03
  static const sequencia = '/sequencia'; // X01

  // Abas
  static const trilha = '/trilha'; // T01 / T02 / T03
  static const novoNivel = '/trilha/$novoNivelSegment'; // X02
  static const novoNivelSegment = 'novo-nivel';
  static const estudo = '/estudo'; // Z01
  static const desafios = '/desafios'; // J01
  static const liga = '/liga'; // R01
  static const perfil = '/perfil'; // E21

  /// Página de amostra dos componentes (desenvolvimento).
  static const amostra = '/amostra';
}
