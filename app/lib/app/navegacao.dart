import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/componentes/barra_navegacao.dart';
import '../design/tema.dart';
import '../features/account/a04_nome_screen.dart';
import '../features/account/a05_entrar_screen.dart';
import '../features/account/a07_entrar_numero_screen.dart';
import '../features/account/a08_codigo_entrar_screen.dart';
import '../features/account/a09_meta_screen.dart';
import '../features/account/h38_conta_criada_screen.dart';
import '../features/challenges/f27_sem_ligacao_screen.dart';
import '../features/challenges/h39_avisos_screen.dart';
import '../features/challenges/j01_jogar_screen.dart';
import '../features/challenges/k01_batalhas_screen.dart';
import '../features/challenges/k02_procurar_screen.dart';
import '../features/challenges/k03_vs_screen.dart';
import '../features/challenges/k04_batalha_pergunta_screen.dart';
import '../features/challenges/k05_batalha_resultado_screen.dart';
import '../features/challenges/k06_turmas_screen.dart';
import '../features/challenges/k07_amigos_screen.dart';
import '../features/challenges/k08_ronda_screen.dart';
import '../features/inicio/home_screen.dart';
// O fluxo novo também tem um EcraPergunta; o B10 antigo sai na etapa 3.
import '../features/jogo/pergunta_screen.dart' as jogo;
import '../features/league/c15_turma_screen.dart';
import '../features/league/r01_ranking_screen.dart';
import '../features/lesson/b10_pergunta_screen.dart';
import '../features/lesson/b11_certo_screen.dart';
import '../features/lesson/b12_errado_screen.dart';
import '../features/lesson/b13_resultado_screen.dart';
import '../features/lesson/b14_verdadeiro_falso_screen.dart';
import '../features/lesson/b15_completa_screen.dart';
import '../features/lesson/x01_sequencia_screen.dart';
import '../features/lesson/x03_sem_vidas_screen.dart';
import '../features/onboarding/a00_splash_screen.dart';
import '../features/onboarding/a06_entrada_screen.dart';
import '../features/profile/e21_perfil_screen.dart';
import '../features/profile/e22_medalhas_screen.dart';
import '../features/profile/e23_progresso_screen.dart';
import '../features/profile/e24_definicoes_screen.dart';
import '../features/profile/e25_dados_screen.dart';
import '../features/profile/e26_notificacoes_screen.dart';
import '../features/profile/e27_conta_screen.dart';
import '../features/profile/e28_editar_perfil_screen.dart';
import '../features/profile/e29_privacidade_screen.dart';
import '../features/profile/h43_apagar_conta_screen.dart';
import '../features/profile/h44_conta_apagada_screen.dart';
import '../features/sample/amostra_screen.dart';
import '../features/shell/abas.dart';
import '../features/shell/em_breve_screen.dart';
import '../features/shell/estrutura_abas.dart';
import '../features/trail/aba_trilha.dart';
import '../features/trail/j02_categorias_screen.dart';
import '../features/trail/x02_novo_nivel_screen.dart';
import 'guarda_conta.dart';
import 'paginas.dart';
import 'rotas.dart';

/// Navegação da app. Arranca no A00 Splash; os testes podem abrir noutro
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
      ..._cover(),
      ..._account(),
      ..._lesson(),
      ..._profile(),
      ..._challenges(),
      _fade(Rotas.turma, const EcraTurma()),
      _fade(Rotas.amostra, const EcraAmostra()),
      ..._fluxo(),
      _tabs(rootKey),
    ],
  );
}

/// Tema do fluxo novo, para os ecrãs que já o usam.
final _temaFluxo = temaDondza();

/// Os ecrãs do fluxo novo (`dondza-fluxo`), já com o tema novo. Na etapa 2
/// a Home passa para dentro das abas e o tema novo passa a ser o da app.
List<RouteBase> _fluxo() => [
  _fade(
    Rotas.inicio,
    Theme(
      data: _temaFluxo,
      child: const EstruturaAbas(atual: Aba.inicio, child: EcraInicio()),
    ),
  ),
  _fade(
    Rotas.jogoPergunta,
    Theme(data: _temaFluxo, child: const jogo.EcraPergunta()),
  ),
];

/// A00 Splash, A06 Capa e o J02 (mudar de tema, a partir da trilha).
List<RouteBase> _cover() => [
  _fade(Rotas.splash, const EcraSplash()),
  _fade(Rotas.entrada, const EcraEntrada()),
  _fade(Rotas.categorias, const EcraCategorias()),
];

/// Um só caminho para entrar: A05 (Google, Facebook ou número) → A07 →
/// A08 código. Conta nova: A04 nome → A09 meta → H38.
List<RouteBase> _account() => [
  _fade(Rotas.entrar, const EcraEntrar()),
  _fade(Rotas.entrarNumero, const EcraEntrarNumero()),
  _fade(Rotas.entrarCodigo, const EcraCodigoEntrar()),
  _fade(Rotas.nome, const EcraNome()),
  _fade(Rotas.meta, const EcraMetaDiaria()),
  _fade(Rotas.perfilCriado, const EcraPerfilPronto()),
];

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

/// Os ecrãs do perfil (E22–E29, H43, H44), em ecrã inteiro por cima das
/// abas. O E21 é a raiz da aba Perfil.
List<RouteBase> _profile() => [
  _fade(Rotas.medalhas, const EcraMedalhas()),
  _fade(Rotas.estatisticas, const EcraEstatisticas()),
  _fade(Rotas.editarPerfil, const EcraEditarPerfil()),
  _fade(Rotas.definicoes, const EcraDefinicoes()),
  _fade(Rotas.poupancaDados, const EcraPoupancaDados()),
  _fade(Rotas.notificacoes, const EcraNotificacoes()),
  _fade(Rotas.contaSeguranca, const EcraContaSeguranca()),
  _fade(Rotas.privacidade, const EcraPrivacidade()),
  _fade(Rotas.apagarConta, const EcraApagarConta()),
  _fade(Rotas.contaApagada, const EcraContaApagada()),
];

/// A batalha 1 contra 1 (K02–K05, K08) e os outros ecrãs dos desafios, em
/// ecrã inteiro por cima das abas. O J01 e o K01 ficam na aba Desafios.
List<RouteBase> _challenges() => [
  _fade(Rotas.procurar, const EcraProcurar()),
  _fade(Rotas.versus, const EcraVersus()),
  _fade(Rotas.batalhaPergunta, const EcraBatalhaPergunta()),
  _fade(Rotas.ronda, const EcraRonda()),
  _fade(Rotas.batalhaResultado, const EcraBatalhaResultado()),
  _fade(Rotas.turmas, const EcraTurmas()),
  _fade(Rotas.amigos, const EcraAmigos()),
  _fade(Rotas.semLigacao, const EcraSemLigacao()),
  _fade(Rotas.avisos, const EcraAvisos()),
];

/// As 5 abas (Trilha, Estudo, Desafios, Liga, Perfil), cada uma com a sua
/// pilha de navegação.
StatefulShellRoute _tabs(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => Abas(navigationShell: shell),
    branches: [
      _trailTab(rootKey),
      _comingSoonTab(Rotas.estudo, 'Estudo'),
      _challengesTab(),
      StatefulShellBranch(routes: [_instant(Rotas.liga, const EcraRanking())]),
      StatefulShellBranch(routes: [_instant(Rotas.perfil, const EcraPerfil())]),
    ],
  );
}

/// Aba Trilha: T04, T01 ou T03 conforme o nível. O X02 abre por cima
/// das abas (sem barra de navegação).
StatefulShellBranch _trailTab(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: Rotas.trilha,
        pageBuilder: (_, state) => instantPage(state, const AbaTrilha()),
        routes: [
          GoRoute(
            path: Rotas.novoNivelSegment,
            parentNavigatorKey: rootKey,
            pageBuilder: (_, state) => fadePage(state, const EcraNivelNovo()),
          ),
        ],
      ),
    ],
  );
}

/// Aba Desafios: J01 e, dentro da aba (com a barra de navegação), o K01.
StatefulShellBranch _challengesTab() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: Rotas.desafios,
        pageBuilder: (_, state) => instantPage(state, const EcraJogar()),
        routes: [
          GoRoute(
            path: Rotas.batalhasSegment,
            pageBuilder: (_, state) => fadePage(state, const EcraBatalhas()),
          ),
        ],
      ),
    ],
  );
}

/// Ramo de uma aba com o ecrã provisório «Em breve».
StatefulShellBranch _comingSoonTab(String path, String title) {
  return StatefulShellBranch(
    routes: [_instant(path, EcraEmBreve(title: title))],
  );
}

GoRoute _fade(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => fadePage(state, screen));

GoRoute _instant(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => instantPage(state, screen));
