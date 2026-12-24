/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã.
abstract final class Rotas {
  // Capa
  static const splash = '/'; // A00
  static const entrada = '/entrada'; // A06

  // Entrar (um só caminho: A05 → A07 → A08; conta nova → A04 → A09 → H38)
  static const entrar = '/entrar'; // A05
  static const entrarNumero = '/entrar/numero'; // A07
  static const entrarCodigo = '/entrar/codigo'; // A08
  static const nome = '/entrar/nome'; // A04
  static const meta = '/entrar/meta'; // A09
  static const perfilCriado = '/entrar/pronto'; // H38

  // Escolher o tema (a partir da trilha ou das estatísticas)
  static const categorias = '/categorias'; // J02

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
  static const trilha = '/trilha'; // T04 / T01 / T03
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

  // Fluxo novo (dondza-fluxo). O comentário diz o nome do ecrã no fluxo.
  static const inicio = '/inicio'; // Home
  static const jogoPergunta = '/jogo/pergunta'; // Pergunta

  /// Página de amostra dos componentes (desenvolvimento).
  static const amostra = '/amostra';
}
