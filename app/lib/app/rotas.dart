import '../core/nivel_trilha.dart';
import '../features/caminho/domain/caminho.dart';
import '../features/disciplinas/domain/disciplina.dart';

/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã no
/// design (o mesmo nome dos goldens em `test/golden/goldens/`).
abstract final class Rotas {
  // Entrada (fluxo 1): Splash → Capa (com a folha «Cria a tua conta»)
  // O arranque: vai logo para o Início (com sessão) ou para a Capa. A
  // entrada animada fica por cima ([EntradaDondza]).
  static const raiz = '/';
  static const capa = '/capa'; // Capa

  // Entrar e registo (fluxo 1): Email → Codigo → (conta nova) Nome
  static const email = '/entrar/email'; // Email
  static const codigo = '/entrar/codigo'; // Codigo
  static const nome = '/registo/nome'; // Nome

  // Textos legais (com ou sem sessão)
  static const termos = '/legal/termos'; // Termos
  static const politicaPrivacidade = '/legal/privacidade'; // Política

  // Disciplinas (fluxo 3): Outras → D_xxx → Q_xxx; D_geo → Geo…
  static const disciplinas = '/disciplinas'; // Outras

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

  // Volta ao mundo (secção 9): entrada → lugar → 5 perguntas → Carimbado.
  // Fica por cima das abas, como a Liga.
  static const mundo = '/mundo'; // 1-entrada
  static const lugarSegmento = 'lugar/:id';
  static String lugar(String id) => '$mundo/lugar/$id'; // 2-lugar
  static const perguntasSegmento = 'perguntas';
  static String perguntasLugar(String id) =>
      '${lugar(id)}/$perguntasSegmento'; // 3-pergunta, 4, 5-carimbado
  static const listaSegmento = 'lista/:etapa';
  static String listaMundo(String etapa) =>
      '$mundo/lista/$etapa'; // 6-mocambique, 7-mundo
  static const mapaSegmento = 'mapa';
  static const mapaMundo = '$mundo/$mapaSegmento'; // 8-mapa
  static const passaporteSegmento = 'passaporte';
  static const passaporte = '$mundo/$passaporteSegmento'; // 9-passaporte

  // Caminho (fluxo 2): T1–T3 → Pergunta → Resultado → Subiu. Com «andou»,
  // a mascote vem a andar do nó anterior (T1: «A caminhar…»).
  static const caminhoSegmento = '/caminho/:id';
  static String caminho(String id, {bool andou = false}) =>
      '/caminho/$id${andou ? '?andou=1' : ''}'; // T1, T2, T3

  // Cada passo: Percebe → Experimenta → Marra. [no] vai de 0 a 4 (o passo
  // 1 é o 0), como na Marra. Voltar no Percebe leva ao caminho.
  static const percebeSegmento = 'percebe/:nivel/:no';
  static String percebe(String id, NivelTrilha nivel, int no) =>
      '/caminho/$id/percebe/${nivel.name}/$no'; // Percebe

  /// Experimenta: a pergunta de aquecimento, depois do quadro.
  static const experimentaSegmento = 'experimenta';
  static String experimenta(String id, NivelTrilha nivel, int no) =>
      '${percebe(id, nivel, no)}/$experimentaSegmento'; // Experimenta

  /// O passo em curso do [progresso]: primeiro o quadro dele, ou a Marra
  /// se ficou [aMeio]. Com o caminho acabado, o caminho (para repetir um
  /// passo).
  static String passoEmCurso(
    String id,
    ProgressoCaminho progresso, {
    bool aMeio = false,
  }) {
    if (progresso.terminado) return caminho(id);
    return aMeio
        ? licao(id, progresso.nivel, progresso.passo)
        : percebe(id, progresso.nivel, progresso.passo);
  }

  static const licaoSegmento = ':nivel/:no';
  static String licao(String id, NivelTrilha nivel, int no) =>
      '/caminho/$id/${nivel.name}/$no'; // Pergunta
  static const resultadoSegmento = 'resultado';
  static String resultadoLicao(String id) =>
      '/caminho/$id/$resultadoSegmento'; // Resultado (5 a 9), Permissoes

  /// «Rever as que falhei»: por cima do resultado, e volta a ele.
  static const reverSegmento = 'rever';
  static String rever(String id) =>
      '${resultadoLicao(id)}/$reverSegmento'; // Rever

  /// SemPermissao. «Continuar sem lembretes» vai para [depois].
  static const lembretes = '/lembretes';
  static String lembretesDepois(String depois) =>
      Uri(path: lembretes, queryParameters: {'depois': depois}).toString();

  // Fluxo 5, estudar com documentos (ecrã inteiro, sem barra inferior)
  static const estudoSessao = '/estudo/nova-sessao'; // Nova sessão
  static const estudoCriar = '/estudo/a-criar'; // A criar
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

  // Abas (fluxo novo): Início, Estudar, Jogar, Progresso, Perfil
  static const inicio = '/inicio'; // Home
  static const estudar = '/estudar'; // Estudar
  static const progresso = '/progresso'; // Prog7

  static const jogar = '/jogar'; // Jogar, JogarVazio, JogarOk, Praticar
  static const liga = '/liga'; // Liga (Liga, Turma, Escola)
  static const perfil = '/perfil'; // Perfil, SkPerfil

  // Perfil (ecrã inteiro, por cima das abas)
  static const medalhas = '/perfil/medalhas'; // Medalhas
  static const editarPerfil = '/perfil/editar'; // EditarPerfil, ClasseEditar
  static const relatorio = '/perfil/relatorio'; // Relatorio
  static const definicoes = '/perfil/definicoes'; // Definicoes
  static const privacidade = '/perfil/definicoes/privacidade'; // Privacidade
  static const creditos = '/perfil/definicoes/privacidade/creditos';
  static const apagarConta = '/perfil/definicoes/apagar'; // ApagarConta
  static const contaApagada = '/conta-apagada'; // ContaApagada

  // Jogar (ecrã inteiro, por cima das abas)
  static const treinoSegmento = '/jogar/treino/:disciplina/:quantidade';
  static String treino(String disciplina, int quantidade) =>
      '/jogar/treino/$disciplina/$quantidade'; // treino de Praticar
  static const procurarSegmento = '/batalhas/procurar';

  /// À procura (Batalha rápida); com [contra], a desforra contra essa
  /// pessoa.
  static String procurar({String? contra}) => Uri(
    path: procurarSegmento,
    queryParameters: contra == null ? null : {'contra': contra},
  ).toString();
  static const encontramos = '/batalhas/encontramos'; // Encontrámos
  static const amigo = '/jogar/amigo'; // Desafia um amigo
  static const duelo = '/batalhas/duelo'; // Duelo
  static const fimDuelo = '/batalhas/fim'; // VitoriaB (e derrota, empate)
  static const bandeiras = '/batalhas/bandeiras'; // Duelo4

  // Salas com amigos
  static const criarSala = '/salas/criar'; // CriarSala, Codigo_Sala
  static const salaSegmento = '/salas/espera/:codigo';
  static String sala(String codigo) => '/salas/espera/$codigo'; // Sala
  static const jogoGrupo = '/salas/jogo'; // o jogo de uma sala
  static const podio = '/salas/podio'; // Podio (e o fim do Duelo4)
}
