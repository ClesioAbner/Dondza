import '../core/nivel_trilha.dart';
import '../features/disciplinas/domain/disciplina.dart';

/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã (os do
/// fluxo novo, `dondza-fluxo`, pelo nome; os antigos pelo código, ex.: B10).
abstract final class Rotas {
  // Entrada (fluxo 1): Splash → Capa → Walk1–3 → Login
  static const splash = '/'; // Splash
  static const capa = '/capa'; // Capa

  /// Walk1, Walk2 e Walk3.
  static String walk(int pagina) => '/apresentacao/$pagina';
  static const walkSegmento = '/apresentacao/:pagina';

  // Entrar e registo (fluxo 1)
  static const login = '/entrar'; // Login
  static const email = '/entrar/email'; // Email
  static const codigo = '/entrar/codigo'; // Codigo
  static const criarPerfil = '/registo/perfil'; // CriarPerfil, Classe
  static const objectivo = '/registo/objectivo'; // Objectivo
  static const dados = '/registo/dados'; // Dados
  static const aPreparar = '/registo/a-preparar'; // APreparar
  static const plano = '/registo/plano'; // Plano

  // Disciplinas (fluxo 3): Outras → D_xxx → Q_xxx; D_geo → Geo…
  static const disciplinas = '/disciplinas'; // Outras

  // Escolhe → Percebe → Experimenta → Pratica (`actualizacao-fluxo`). O
  // Percebe fica logo a seguir às Disciplinas: voltar leva a elas.
  static const percebeSegmento = 'percebe/:id';
  static String percebe(String id) => '$disciplinas/percebe/$id'; // Percebe

  /// Experimenta: a pergunta de aquecimento, por cima do quadro.
  static const experimentaSegmento = 'experimenta';
  static String experimenta(String id) =>
      '${percebe(id)}/$experimentaSegmento'; // Experimenta

  /// Pratica: o quiz da disciplina, ou os quatro modos da Geografia.
  static String praticar(String id) =>
      id == Disciplina.geografia ? disciplina(id) : jogoDisciplina(id);
  static const disciplinaSegmento = ':id';
  static String disciplina(String id) => '$disciplinas/$id'; // D_xxx, D_geo
  static const jogoSegmento = 'jogo';
  static String jogoDisciplina(String id) =>
      '$disciplinas/$id/$jogoSegmento'; // Q_xxx
  static const modoSegmento = 'jogo/:modo';
  static String jogoGeo(String modo) =>
      '$disciplinas/geo/$jogoSegmento/$modo'; // GeoBandeira, GeoEscolhe…

  // Caminho (fluxo 2): T1–T3 → Pergunta → Resultado → Subiu. Com «andou»,
  // a mascote vem a andar do nó anterior (T1: «A caminhar…»).
  static const caminhoSegmento = '/caminho/:id';
  static String caminho(String id, {bool andou = false}) =>
      '/caminho/$id${andou ? '?andou=1' : ''}'; // T1, T2, T3
  static const licaoSegmento = ':nivel/:no';
  static String licao(String id, NivelTrilha nivel, int no) =>
      '/caminho/$id/${nivel.name}/$no'; // Pergunta
  static const resultadoSegmento = 'resultado';
  static String resultadoLicao(String id) =>
      '/caminho/$id/$resultadoSegmento'; // Resultado, Permissoes
  static const subiuSegmento = 'subiu';
  static String subiu(String id) => '/caminho/$id/$subiuSegmento'; // Subiu

  /// SemPermissao. «Continuar sem lembretes» vai para [depois].
  static const lembretes = '/lembretes';
  static String lembretesDepois(String depois) =>
      Uri(path: lembretes, queryParameters: {'depois': depois}).toString();

  // Fluxo 5, estudar com documentos (ecrã inteiro, sem barra inferior)
  static const estudoOpcoes = '/estudo/opcoes'; // Opcoes
  static const estudoGerar = '/estudo/gerar'; // Gerar
  static const estudoErroSegmento = '/estudo/erro/:tipo';
  static String estudoErro({required bool scan}) =>
      '/estudo/erro/${scan ? 'scan' : 'ficheiro'}'; // ErroScan, ErroFicheiro
  static const estudoDocSegmento = '/estudo/doc/:id';
  static String estudoDoc(String id, {bool erros = false}) =>
      '/estudo/doc/$id${erros ? '?erros=1' : ''}'; // QuizDoc, Aberta
  static const estudoReportarSegmento = '/estudo/reportar/:id';
  static String estudoReportar(String id, String pergunta) => Uri(
    path: '/estudo/reportar/$id',
    queryParameters: {'p': pergunta},
  ).toString(); // Reportar, Reportado
  static const estudoFimSegmento = '/estudo/fim/:id';
  static String estudoFim(String id) => '/estudo/fim/$id'; // FimEstudo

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

  // Abas (fluxo novo): Início, Estudar, Jogar, Progresso, Perfil
  static const inicio = '/inicio'; // Home
  static const estudar = '/estudar'; // Estudar
  static const progresso = '/progresso'; // Prog7

  // Trilha antiga, dentro da aba Início até à etapa 4 (Caminho)
  static const trilha = '/inicio/$trilhaSegment'; // T04 / T01 / T03
  static const trilhaSegment = 'trilha';
  static const novoNivel = '$trilha/$novoNivelSegment'; // X02
  static const novoNivelSegment = 'novo-nivel';
  static const jogar = '/jogar'; // Jogar, JogarVazio, JogarOk, Praticar
  static const liga = '/liga'; // R01
  static const turma = '/liga/turma'; // C15
  static const perfil = '/perfil'; // Perfil, SkPerfil

  // Perfil (ecrã inteiro, por cima das abas)
  static const medalhas = '/perfil/medalhas'; // E22
  static const estatisticas = '/perfil/estatisticas'; // E23
  static const editarPerfil = '/perfil/editar'; // EditarPerfil, ClasseEditar
  static const relatorio = '/perfil/relatorio'; // Relatorio
  static const definicoes = '/perfil/definicoes'; // Definicoes
  static const poupancaDados = '/perfil/definicoes/dados'; // E25
  static const notificacoes = '/perfil/definicoes/notificacoes'; // E26
  static const contaSeguranca = '/perfil/definicoes/conta'; // E27
  static const privacidade = '/perfil/definicoes/privacidade'; // E29
  static const apagarConta = '/perfil/definicoes/conta/apagar'; // ApagarConta
  static const contaApagada = '/conta-apagada'; // ContaApagada

  // Jogar (ecrã inteiro, por cima das abas)
  static const treinoSegmento = '/jogar/treino/:disciplina/:quantidade';
  static String treino(String disciplina, int quantidade) =>
      '/jogar/treino/$disciplina/$quantidade'; // treino de Praticar
  static const batalhas = '/batalhas'; // Batalhas
  static const procurarSegmento = '/batalhas/procurar';

  /// Procurar; com [contra], a desforra contra essa pessoa.
  static String procurar(String disciplina, {String? contra}) => Uri(
    path: procurarSegmento,
    queryParameters: {'d': disciplina, 'contra': ?contra},
  ).toString();
  static const duelo = '/batalhas/duelo'; // Duelo
  static const fimDuelo = '/batalhas/fim'; // VitoriaB (e derrota, empate)
  static const bandeiras = '/batalhas/bandeiras'; // Duelo4

  // Salas com amigos
  static const criarSala = '/salas/criar'; // CriarSala, Codigo_Sala
  static const salaSegmento = '/salas/espera/:codigo';
  static String sala(String codigo) => '/salas/espera/$codigo'; // Sala
  static const jogoGrupo = '/salas/jogo'; // o jogo de uma sala
  static const podio = '/salas/podio'; // Podio (e o fim do Duelo4)

  /// Página de amostra dos componentes (desenvolvimento).
  static const amostra = '/amostra';
}
