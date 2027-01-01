import '../core/nivel_trilha.dart';
import '../features/caminho/domain/caminho.dart';
import '../features/disciplinas/domain/disciplina.dart';
import '../features/estudo/domain/documento.dart';
import '../features/legal/texto_legal.dart';

/// Caminhos das rotas, num só sítio. O comentário diz o ID do ecrã no
/// design (o mesmo nome dos goldens em `test/golden/goldens/`).
abstract final class Rotas {
  // Entrada: Splash → Capa («Criar conta» ou «Já tenho conta»)
  // O arranque: vai logo para o Início (com sessão) ou para a Capa. A
  // entrada animada fica por cima ([EntradaDondza]).
  static const raiz = '/';
  static const capa = '/capa'; // Capa

  // Entrar e criar conta (autenticacao-dondza). O e-mail já escrito passa
  // de uma página para a outra no `extra`.
  static const criarConta = '/conta/criar'; // 1-criar-conta
  static const entrar = '/conta/entrar'; // 2-entrar
  static const deNovo = '/conta/de-novo'; // 2-ja-usou-este-telemovel
  static const esqueciPassword = '/conta/esqueci'; // 3-esqueci-a-password
  static const verEmail = '/conta/ver-email'; // 3-ver-o-e-mail
  static const confirmarEmail = '/conta/confirmar'; // 4-confirmar-o-e-mail
  static const nome = '/registo/nome'; // 1-se-faltar-o-nome

  // Textos legais (com ou sem sessão)
  static const termos = '/legal/termos'; // Termos
  static const politicaPrivacidade = '/legal/privacidade'; // Política
  static const pastaLegal = '/legal/';
  static const legalSegmento = '$pastaLegal:texto'; // 7-politica
  static String legal(TextoLegal texto) => '$pastaLegal${texto.nome}';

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

  // Volta ao mundo (secção 9): capa → entrada → lugar → 6 perguntas →
  // Faltam, Lugar feito ou Carimbado.
  // Fica por cima das abas, como a Liga.
  static const mundo = '/mundo'; // 1-entrada
  static const lugarSegmento = 'lugar/:id';
  static String lugar(String id) => '$mundo/lugar/$id'; // 2-lugar
  static const perguntasSegmento = 'perguntas';
  static String perguntasLugar(String id) =>
      '${lugar(id)}/$perguntasSegmento'; // 3-pergunta, 4, 5-carimbado
  static const listaSegmento = 'lista/:zona';

  /// A lista de uma zona (`maputo`, `africa`), ou de uma secção
  /// (`mocambique`, `mundo`), que abre na zona do lugar a seguir.
  static String listaMundo(String zona) =>
      '$mundo/lista/$zona'; // 6-mocambique, 7-mundo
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

  // Avisos: o que não existe, a manutenção, os erros do servidor, a
  // versão nova e a falta de rede. Abrem por cima de tudo.
  static const naoExiste = '/avisos/nao-existe'; // 1-404
  static const manutencao = '/avisos/manutencao'; // 2-manutencao
  static const erroNosso = '/avisos/erro'; // 3-erro-nosso
  static const versaoNova = '/avisos/versao-nova'; // 4-versao-nova
  static const semInternet = '/avisos/sem-internet'; // 5-sem-internet

  /// Se [caminho] é um passo ou um quiz a meio: a manutenção e a falta de
  /// rede não o tapam.
  static bool aMeioDeUmQuiz(String caminho) =>
      (caminho.startsWith('/caminho/') &&
          caminho.split('/').length > 3 &&
          !caminho.contains('/$resultadoSegmento')) ||
      caminho.contains('/$jogoSegmento') ||
      caminho.endsWith('/$perguntasSegmento');

  /// Lembretes: a hora, os dias e os outros avisos (`2-lembretes`).
  static const lembretes = '/lembretes';

  /// Depois do primeiro passo passado (`1-depois-do-primeiro-passo`):
  /// segue para [depois].
  static const primeiroLembreteSegmento = '/lembretes/primeiro';
  static String primeiroLembrete({
    required String depois,
    required String disciplina,
    required int passo,
  }) => Uri(
    path: primeiroLembreteSegmento,
    queryParameters: {
      'depois': depois,
      'disciplina': disciplina,
      'passo': '$passo',
    },
  ).toString();

  // Fluxo 5, estudar com documentos (ecrã inteiro, sem barra inferior)
  static const estudoSessao = '/estudo/nova-sessao'; // Nova sessão
  static const estudoCriar = '/estudo/a-criar'; // A criar
  static const estudoErroSegmento = '/estudo/erro/:tipo';
  static String estudoErro(
    ProblemaFicheiro problema, {
    String? nome,
    int? paginas,
  }) => Uri(
    path: '/estudo/erro/${problema.name}',
    queryParameters: {
      'nome': ?nome,
      if (paginas != null) 'paginas': '$paginas',
    },
  ).toString(); // 12-ficheiro-ilegivel
  static const estudoAntesDeEnviar =
      '/estudo/antes-de-enviar'; // 0-antes-de-enviar
  static const estudoDocSegmento = '/estudo/doc/:id';
  static String estudoDoc(String id, {bool erros = false}) =>
      '/estudo/doc/$id${erros ? '?erros=1' : ''}'; // QuizDoc, Aberta
  static const estudoFimSegmento = '/estudo/fim/:id';
  static String estudoFim(String id) => '/estudo/fim/$id'; // FimEstudo

  // Abas (fluxo novo): Início, Estudar, Jogar, Progresso, Perfil
  static const inicio = '/inicio'; // Home
  static const estudar = '/estudar'; // Estudar
  static const progresso = '/progresso'; // Prog7

  static const jogar = '/jogar'; // Jogar
  static const liga = '/liga'; // Liga (Liga, Turma, Escola)

  /// A Liga já na aba Turma (depois de entrar numa turma).
  static const ligaTurma = '/liga?aba=turma';

  // Turmas
  static const entrarTurmaCaminho = '/turmas/entrar'; // 4-entrar-com-codigo

  /// Entrar numa turma; com o [codigo] do convite, já escrito.
  static String entrarTurma([String? codigo]) => Uri(
    path: entrarTurmaCaminho,
    queryParameters: {'codigo': ?codigo},
  ).toString();

  /// O link do convite para uma turma: abre Entrar numa turma.
  static const conviteTurma = '/turma/:codigo';
  static const perfil = '/perfil'; // Perfil, SkPerfil

  // Perfil (ecrã inteiro, por cima das abas)
  static const medalhas = '/perfil/medalhas'; // Medalhas
  static const editarPerfil = '/perfil/editar'; // EditarPerfil, ClasseEditar
  static const avatar = '/perfil/avatar'; // 6-escolher-avatar

  /// O avatar na primeira vez em Jogar, com «Agora não».
  static const primeiraVez = 'primeira';
  static const avatarPrimeiraVez = '$avatar?$primeiraVez=1';
  static const relatorio = '/perfil/relatorio'; // Relatorio
  static const definicoes = '/perfil/definicoes'; // Definicoes
  static const metaDiaria = '/perfil/definicoes/meta'; // 2-meta-diaria
  static const conta = '/perfil/definicoes/conta'; // 4-a-tua-conta
  static const osTeusDados =
      '/perfil/definicoes/conta/dados'; // 6-os-teus-dados
  static const ajuda = '/perfil/ajuda'; // 8-ajuda
  static const privacidade = '/perfil/definicoes/privacidade'; // Privacidade
  static const creditos = '/perfil/definicoes/privacidade/creditos';
  static const agradecimentos =
      '/perfil/definicoes/privacidade/agradecimentos'; // Agradecimentos
  static const bloqueadas = '/perfil/definicoes/privacidade/bloqueadas';
  static const apagarConta = '/perfil/definicoes/apagar'; // ApagarConta

  // Jogar (ecrã inteiro, por cima das abas)
  static const sozinho = '/jogar/sozinho'; // 11-sozinho
  static const jogoSozinhoSegmento = '/jogar/sozinho/jogo';

  /// O jogo do Sozinho com a [escolha] (`mat` ou `mistura`) e [quantidade].
  static String jogoSozinho(String escolha, int quantidade) =>
      '$jogoSozinhoSegmento?escolha=$escolha&n=$quantidade';
  static const procurarSegmento = '/batalhas/procurar';

  /// À procura (Batalha rápida); com [contra], a desforra contra essa
  /// pessoa.
  static String procurar({String? contra}) => Uri(
    path: procurarSegmento,
    queryParameters: contra == null ? null : {'contra': contra},
  ).toString();
  static const encontramos = '/batalhas/encontramos'; // Encontrámos
  static const amigo = '/jogar/amigo'; // Desafia um amigo

  /// «Desafiar» nas opções de uma pessoa: o desafio já com ela escolhida.
  static String desafiar(String pessoa) =>
      Uri(path: amigo, queryParameters: {'para': pessoa}).toString();
  static const desafioRecebidoSegmento = '/jogar/desafio/:id';
  static String desafioRecebido(String id) =>
      '/jogar/desafio/$id'; // 5-desafio-recebido
  static const faltaAmigo = '/batalhas/falta'; // 5-falta-o-amigo
  static const duelo = '/batalhas/duelo'; // Duelo
  static const fimDuelo = '/batalhas/fim'; // VitoriaB (e derrota, empate)
  static const reverBatalha = '/batalhas/fim/rever'; // as que falhei
  // Bandeiras (secção 6.1)
  static const bandeiras = '/jogar/bandeiras'; // 1-com-quem-jogas
  static const jogoBandeirasSegmento = '/jogar/bandeiras/:modo';

  /// Sozinho (`sozinho`) ou contra o Dondo (`dondo`).
  static String jogoBandeiras(String modo) => '/jogar/bandeiras/$modo';

  /// O Duelo de bandeiras a quatro, com a pergunta de cultura (fase 2).
  static const dueloBandeiras = '/batalhas/bandeiras/duelo'; // Duelo4

  // Salas com amigos
  static const criarSala = '/salas/criar'; // CriarSala

  /// Uma sala nova já em «10 bandeiras».
  static const criarSalaBandeiras = '$criarSala?jogo=bandeiras';
  static const entrarSala = '/salas/entrar'; // 7-entrar-numa-sala
  static const salaSegmento = '/salas/espera/:codigo';
  static String sala(String codigo) => '/salas/espera/$codigo'; // Sala
  static const jogoGrupo = '/salas/jogo'; // o jogo de uma sala
  static const classificacao =
      '/salas/classificacao'; // 10-classificacao-da-sala (e o fim do Duelo4)
}
