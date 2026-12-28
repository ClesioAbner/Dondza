import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/nivel_trilha.dart';
import '../design/tema.dart';
import '../features/aprender/experimenta_screen.dart';
import '../features/aprender/percebe_screen.dart';
import '../features/caminho/caminho_screen.dart';
import '../features/caminho/domain/caminho.dart';
import '../features/caminho/licao_screen.dart';
import '../features/caminho/resultado_screen.dart';
import '../features/caminho/subiu_screen.dart';
import '../features/conta/a_preparar_screen.dart';
import '../features/conta/codigo_screen.dart';
import '../features/conta/criar_perfil_screen.dart';
import '../features/conta/dados_screen.dart';
import '../features/conta/email_screen.dart';
import '../features/conta/login_screen.dart';
import '../features/conta/objectivo_screen.dart';
import '../features/conta/plano_screen.dart';
import '../features/disciplinas/disciplina_screen.dart';
import '../features/disciplinas/disciplinas_screen.dart';
import '../features/disciplinas/domain/disciplina.dart';
import '../features/disciplinas/domain/fonte_ronda.dart';
import '../features/disciplinas/geografia_screen.dart';
import '../features/disciplinas/quiz_screen.dart';
import '../features/entrada/capa_screen.dart';
import '../features/entrada/splash_screen.dart';
import '../features/entrada/walk_screen.dart';
import '../features/estudo/estudar_screen.dart';
import '../features/inicio/home_screen.dart';
import '../features/jogar/batalhas_screen.dart';
import '../features/jogar/duelo_screen.dart';
import '../features/jogar/fim_duelo_screen.dart';
import '../features/jogar/jogar_screen.dart';
import '../features/jogar/procurar_screen.dart';
import '../features/league/c15_turma_screen.dart';
import '../features/league/r01_ranking_screen.dart';
import '../features/lembretes/sem_permissao_screen.dart';
import '../features/lesson/b10_pergunta_screen.dart';
import '../features/lesson/b11_certo_screen.dart';
import '../features/lesson/b12_errado_screen.dart';
import '../features/lesson/b13_resultado_screen.dart';
import '../features/lesson/b14_verdadeiro_falso_screen.dart';
import '../features/lesson/b15_completa_screen.dart';
import '../features/lesson/x01_sequencia_screen.dart';
import '../features/lesson/x03_sem_vidas_screen.dart';
import '../features/perfil/apagar_conta_screen.dart';
import '../features/perfil/conta_apagada_screen.dart';
import '../features/perfil/definicoes_screen.dart';
import '../features/perfil/editar_perfil_screen.dart';
import '../features/perfil/perfil_screen.dart';
import '../features/perfil/relatorio_screen.dart';
import '../features/profile/e22_medalhas_screen.dart';
import '../features/profile/e23_progresso_screen.dart';
import '../features/profile/e25_dados_screen.dart';
import '../features/profile/e26_notificacoes_screen.dart';
import '../features/profile/e27_conta_screen.dart';
import '../features/profile/e29_privacidade_screen.dart';
import '../features/progresso/progresso_screen.dart';
import '../features/salas/criar_sala_screen.dart';
import '../features/salas/domain/jogo_grupo.dart';
import '../features/salas/jogo_grupo_screen.dart';
import '../features/salas/podio_screen.dart';
import '../features/salas/sala_screen.dart';
import '../features/sample/amostra_screen.dart';
import '../features/shell/estrutura_abas.dart';
import '../features/trail/aba_trilha.dart';
import '../features/trail/j02_categorias_screen.dart';
import '../features/trail/x02_novo_nivel_screen.dart';
import 'guarda_conta.dart';
import 'navegacao_estudo.dart';
import 'paginas.dart';
import 'rotas.dart';

/// Navegação da app. Arranca no Splash; os testes podem abrir noutro
/// ecrã com [initialLocation]. [signedIn] diz se há sessão: sem ela só se
/// abre a capa e o caminho para entrar ([GuardaConta]).
GoRouter buildRouter({
  String initialLocation = Rotas.splash,
  required bool Function() signedIn,
}) {
  // Navegador de raiz: os ecrãs de ecrã inteiro abrem por cima das abas.
  final rootKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    redirect: (_, state) =>
        GuardaConta.redirect(signedIn: signedIn(), path: state.uri.path),
    routes: [
      ..._entrada(),
      ..._registo(),
      _fade(Rotas.categorias, const EcraCategorias()),
      ..._lesson(),
      ..._profile(),
      ..._jogar(),
      _fade(Rotas.turma, const EcraTurma()),
      _fade(Rotas.amostra, const EcraAmostra()),
      _caminho(),
      _lembretes(),
      _disciplinas(),
      ...rotasEstudo(_novo),
      _fade(Rotas.liga, const EcraRanking()),
      _abas(rootKey),
    ],
  );
}

/// Tema do fluxo novo, para os ecrãs que já o usam. Os antigos continuam
/// com o tema de `aparencia.dart` até a etapa deles os substituir.
final _temaFluxo = temaDondza();

/// Um ecrã do fluxo novo, com o tema novo.
Widget _novo(Widget ecra) => Theme(data: _temaFluxo, child: ecra);

/// Fluxo 1, entrada: Splash → Capa → Walk1–3.
List<RouteBase> _entrada() => [
  _fade(Rotas.splash, _novo(const EcraSplash())),
  _fade(Rotas.capa, _novo(const EcraCapa())),
  GoRoute(
    path: Rotas.walkSegmento,
    pageBuilder: (_, state) {
      final pagina = int.tryParse(state.pathParameters['pagina'] ?? '') ?? 1;
      return fadePage(
        state,
        _novo(EcraWalk(pagina: pagina.clamp(1, EcraWalk.total))),
      );
    },
  ),
];

/// Fluxo 1, entrar e registo: Login → Numero → Codigo → CriarPerfil
/// (Classe) → Objectivo → Dados → APreparar → Plano.
List<RouteBase> _registo() => [
  _fade(Rotas.login, _novo(const EcraLogin())),
  _fade(Rotas.email, _novo(const EcraEmail())),
  _fade(Rotas.codigo, _novo(const EcraCodigo())),
  _fade(Rotas.criarPerfil, _novo(const EcraCriarPerfil())),
  _fade(Rotas.objectivo, _novo(const EcraObjectivo())),
  _fade(Rotas.dados, _novo(const EcraDados())),
  _fade(Rotas.aPreparar, _novo(const EcraAPreparar())),
  _fade(Rotas.plano, _novo(const EcraPlano())),
];

/// Fluxo 2, o Caminho de uma disciplina: T1–T3 → Pergunta → Resultado →
/// Subiu. Em ecrã inteiro, sem a barra das abas.
GoRoute _caminho() => GoRoute(
  path: Rotas.caminhoSegmento,
  pageBuilder: (_, state) => fadePage(
    state,
    _novo(
      EcraCaminho(
        // Voltar de uma lição com «andou» faz o mapa de novo, para a mascote
        // andar.
        key: ValueKey(state.uri.toString()),
        disciplina: state.pathParameters['id']!,
        andou: state.uri.queryParameters['andou'] == '1',
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: Rotas.resultadoSegmento,
      pageBuilder: (_, state) => fadePage(
        state,
        _novo(EcraResultado(disciplina: state.pathParameters['id']!)),
      ),
    ),
    GoRoute(
      path: Rotas.subiuSegmento,
      pageBuilder: (_, state) => fadePage(
        state,
        _novo(EcraSubiu(disciplina: state.pathParameters['id']!)),
      ),
    ),
    GoRoute(
      path: Rotas.licaoSegmento,
      redirect: (_, state) => _licao(state) == null
          ? Rotas.caminho(state.pathParameters['id']!)
          : null,
      pageBuilder: (_, state) {
        final (nivel, no) = _licao(state)!;
        return fadePage(
          state,
          _novo(
            EcraLicao(
              disciplina: state.pathParameters['id']!,
              nivel: nivel,
              no: no,
            ),
          ),
        );
      },
    ),
  ],
);

/// O nível e o nó de `/caminho/:id/:nivel/:no`; `null` se não existem.
(NivelTrilha, int)? _licao(GoRouterState state) {
  final nivel = NivelTrilha.values.asNameMap()[state.pathParameters['nivel']];
  final no = int.tryParse(state.pathParameters['no'] ?? '');
  if (nivel == null || no == null || no < 0 || no >= RegrasCaminho.nos) {
    return null;
  }
  return (nivel, no);
}

/// SemPermissao, depois de recusar as notificações.
GoRoute _lembretes() => GoRoute(
  path: Rotas.lembretes,
  pageBuilder: (_, state) {
    final depois = state.uri.queryParameters['depois'];
    return fadePage(
      state,
      _novo(
        EcraSemPermissao(
          depois: depois != null && depois.startsWith('/')
              ? depois
              : Rotas.inicio,
        ),
      ),
    );
  },
);

/// Fluxo 3, disciplinas: Outras → D_xxx → Q_xxx e o menu de Geografia
/// (D_geo) com os seus 4 jogos. Em ecrã inteiro, sem a barra das abas.
GoRoute _disciplinas() => GoRoute(
  path: Rotas.disciplinas,
  pageBuilder: (_, state) => fadePage(state, _novo(const EcraDisciplinas())),
  routes: [
    // Antes de `:id`, para «percebe» não ser lido como uma disciplina.
    GoRoute(
      path: Rotas.percebeSegmento,
      pageBuilder: (_, state) =>
          fadePage(state, _novo(EcraPercebe(id: state.pathParameters['id']!))),
      routes: [
        GoRoute(
          path: Rotas.experimentaSegmento,
          pageBuilder: (_, state) => fadePage(
            state,
            _novo(EcraExperimenta(id: state.pathParameters['id']!)),
          ),
        ),
      ],
    ),
    GoRoute(
      path: Rotas.disciplinaSegmento,
      pageBuilder: (_, state) {
        final id = state.pathParameters['id']!;
        return fadePage(
          state,
          _novo(
            id == Disciplina.geografia
                ? const EcraGeografia()
                : EcraDisciplina(id: id),
          ),
        );
      },
      routes: [
        GoRoute(
          path: Rotas.jogoSegmento,
          pageBuilder: (_, state) {
            final id = state.pathParameters['id']!;
            return fadePage(
              state,
              _novo(
                EcraQuiz(
                  fonte: FonteDisciplina(id),
                  voltarPara: Rotas.disciplina(id),
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: Rotas.modoSegmento,
          redirect: (_, state) =>
              ModoGeo.deCaminho(state.pathParameters['modo']) == null
              ? Rotas.disciplina(Disciplina.geografia)
              : null,
          pageBuilder: (_, state) {
            final modo = ModoGeo.deCaminho(state.pathParameters['modo'])!;
            return fadePage(
              state,
              _novo(
                EcraQuiz(
                  fonte: FonteGeo(modo),
                  voltarPara: Rotas.disciplina(Disciplina.geografia),
                ),
              ),
            );
          },
        ),
      ],
    ),
  ],
);

/// A lição e os avisos, em ecrã inteiro (sem barra de navegação).
/// O B11 e o B12 não têm transição: o painel de feedback sobe sozinho.
List<RouteBase> _lesson() => [
  _fade(Rotas.pergunta, const EcraPergunta()),
  _fade(Rotas.verdadeiroFalso, const EcraVerdadeiroFalso()),
  _fade(Rotas.completar, const EcraCompletaFrase()),
  _instant(Rotas.certo, const EcraCerto()),
  _instant(Rotas.errado, const EcraErrado()),
  _fade(Rotas.resultado, const EcraLicaoCompleta()),
  _fade(Rotas.semVidas, const EcraSemVidas()),
  _fade(Rotas.sequencia, const EcraSequencia()),
];

/// Os ecrãs do perfil, em ecrã inteiro por cima das abas. O Perfil é a raiz
/// da aba. Medalhas (E22), estatísticas (E23), dados (E25), notificações
/// (E26), conta (E27) e privacidade (E29) são ainda os ecrãs antigos: o
/// fluxo novo não os redesenhou.
List<RouteBase> _profile() => [
  _fade(Rotas.medalhas, const EcraMedalhas()),
  _fade(Rotas.estatisticas, const EcraEstatisticas()),
  _fade(Rotas.editarPerfil, _novo(const EcraEditarPerfil())),
  _fade(Rotas.relatorio, _novo(const EcraRelatorio())),
  _fade(Rotas.definicoes, _novo(const EcraDefinicoes())),
  _fade(Rotas.poupancaDados, const EcraPoupancaDados()),
  _fade(Rotas.notificacoes, const EcraNotificacoes()),
  _fade(Rotas.contaSeguranca, const EcraContaSeguranca()),
  _fade(Rotas.privacidade, const EcraPrivacidade()),
  _fade(Rotas.apagarConta, _novo(const EcraApagarConta())),
  _fade(Rotas.contaApagada, _novo(const EcraContaApagada())),
];

/// Fluxo 4, Jogar (etapa 6), em ecrã inteiro por cima das abas: o treino de
/// Praticar; Batalhas → Procurar → Duelo → VitoriaB; o Duelo de bandeiras
/// (Duelo4); e as salas: CriarSala (com o Codigo_Sala) → Sala → jogo →
/// Podio.
List<RouteBase> _jogar() => [
  GoRoute(
    path: Rotas.treinoSegmento,
    pageBuilder: (_, state) {
      final disciplina = state.pathParameters['disciplina'] ?? 'mat';
      final quantidade =
          int.tryParse(state.pathParameters['quantidade'] ?? '') ?? 5;
      return fadePage(
        state,
        _novo(
          EcraQuiz(
            fonte: FonteTreino(
              disciplina: disciplina,
              quantidade: quantidade.clamp(1, 20),
            ),
            voltarPara: Rotas.jogar,
          ),
        ),
      );
    },
  ),
  _fade(Rotas.batalhas, _novo(const EcraBatalhas())),
  GoRoute(
    path: Rotas.procurarSegmento,
    pageBuilder: (_, state) {
      final consulta = state.uri.queryParameters;
      return fadePage(
        state,
        _novo(
          EcraProcurar(
            // Uma procura nova (a desforra) começa do zero.
            key: ValueKey(state.uri.toString()),
            disciplina: consulta['d'] ?? 'mat',
            contra: consulta['contra'],
          ),
        ),
      );
    },
  ),
  _fade(Rotas.duelo, _novo(const EcraDuelo())),
  _fade(Rotas.fimDuelo, _novo(const EcraFimDuelo())),
  _fade(
    Rotas.bandeiras,
    _novo(const EcraJogoGrupo(aComecar: DueloBandeiras())),
  ),
  _fade(Rotas.criarSala, _novo(const EcraCriarSala())),
  GoRoute(
    path: Rotas.salaSegmento,
    pageBuilder: (_, state) => fadePage(
      state,
      _novo(EcraSala(codigo: state.pathParameters['codigo']!)),
    ),
  ),
  _fade(Rotas.jogoGrupo, _novo(const EcraJogoGrupo())),
  _fade(Rotas.podio, _novo(const EcraPodio())),
];

/// As 5 abas do fluxo novo (Início, Estudar, Jogar, Progresso, Perfil),
/// cada uma com a sua pilha.
StatefulShellRoute _abas(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, navegacao) => EstruturaAbas(navegacao: navegacao),
    branches: [
      _abaInicio(rootKey),
      StatefulShellBranch(
        routes: [_instant(Rotas.estudar, _novo(const EcraEstudar()))],
      ),
      _abaJogar(),
      StatefulShellBranch(
        routes: [_instant(Rotas.progresso, _novo(const EcraProgresso()))],
      ),
      StatefulShellBranch(
        routes: [_instant(Rotas.perfil, _novo(const EcraPerfil()))],
      ),
    ],
  );
}

/// Aba Início: a Home e, por baixo dela, a trilha antiga (até ao Caminho
/// da etapa 4). O X02 abre por cima das abas.
StatefulShellBranch _abaInicio(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: Rotas.inicio,
        pageBuilder: (_, state) =>
            instantPage(state, _novo(const EcraInicio())),
        routes: [
          GoRoute(
            path: Rotas.trilhaSegment,
            pageBuilder: (_, state) => fadePage(state, const AbaTrilha()),
            routes: [
              GoRoute(
                path: Rotas.novoNivelSegment,
                parentNavigatorKey: rootKey,
                pageBuilder: (_, state) =>
                    fadePage(state, const EcraNivelNovo()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Aba Jogar: Jogar, JogarVazio e JogarOk.
StatefulShellBranch _abaJogar() => StatefulShellBranch(
  routes: [_instant(Rotas.jogar, _novo(const EcraJogar()))],
);

GoRoute _fade(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => fadePage(state, screen));

GoRoute _instant(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => instantPage(state, screen));
