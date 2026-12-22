/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã.
abstract final class Rotas {
  // Primeira vez
  static const splash = '/'; // A00
  static const entrada = '/entrada'; // A06
  static const categorias = '/categorias'; // J02
  static const guardar = '/guardar'; // H42

  // Entrar
  static const entrar = '/entrar'; // A05
  static const entrarNumero = '/entrar/numero'; // A07
  static const entrarCodigo = '/entrar/codigo'; // A08

  // Criar perfil
  static const criarPerfil = '/criar-perfil'; // A03
  static const criarConta = '/criar-perfil/conta'; // A04
  static const criarCodigo = '/criar-perfil/codigo'; // H37
  static const meta = '/criar-perfil/meta'; // A09
  static const perfilCriado = '/criar-perfil/pronto'; // H38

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
  static const batalhas = '/desafios/$batalhasSegment'; // K01
  static const batalhasSegment = 'batalhas';
  static const liga = '/liga'; // R01
  static const turma = '/liga/turma'; // C15
  static const perfil = '/perfil'; // E21

  // Perfil (ecrã inteiro, por cima das abas)
  static const medalhas = '/perfil/medalhas'; // E22
  static const estatisticas = '/perfil/estatisticas'; // E23
  static const editarPerfil = '/perfil/editar'; // E28
  static const definicoes = '/perfil/definicoes'; // E24
  static const poupancaDados = '/perfil/definicoes/dados'; // E25
  static const notificacoes = '/perfil/definicoes/notificacoes'; // E26
  static const contaSeguranca = '/perfil/definicoes/conta'; // E27
  static const privacidade = '/perfil/definicoes/privacidade'; // E29
  static const apagarConta = '/perfil/definicoes/conta/apagar'; // H43
  static const contaApagada = '/conta-apagada'; // H44

  // Desafios (ecrã inteiro, por cima das abas)
  static const procurar = '/batalha/procurar'; // K02
  static const versus = '/batalha/vs'; // K03
  static const batalhaPergunta = '/batalha/pergunta'; // K04
  static const ronda = '/batalha/ronda'; // K08
  static const batalhaResultado = '/batalha/resultado'; // K05
  static const turmas = '/desafios/turmas'; // K06
  static const amigos = '/desafios/amigos'; // K07
  static const semLigacao = '/sem-ligacao'; // F27
  static const avisos = '/avisos'; // H39

  /// Página de amostra dos componentes (desenvolvimento).
  static const amostra = '/amostra';
}
