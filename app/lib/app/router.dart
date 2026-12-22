import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/a03_criar_perfil_screen.dart';
import '../features/account/a04_conta_screen.dart';
import '../features/account/a05_entrar_screen.dart';
import '../features/account/a07_entrar_numero_screen.dart';
import '../features/account/a08_codigo_entrar_screen.dart';
import '../features/account/a09_meta_screen.dart';
import '../features/account/h37_codigo_screen.dart';
import '../features/account/h38_conta_criada_screen.dart';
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
import '../features/onboarding/h42_guardar_screen.dart';
import '../features/onboarding/j02_categorias_screen.dart';
import '../features/sample/amostra_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/em_breve_screen.dart';
import '../features/trail/trilha_tab.dart';
import '../features/trail/x02_novo_nivel_screen.dart';
import 'pages.dart';
import 'routes.dart';

/// Navegação da app. Arranca no A00 Splash; os testes podem abrir noutro
/// ecrã com [initialLocation].
GoRouter buildRouter({String initialLocation = AppRoutes.splash}) {
  // Navegador de raiz: os ecrãs de ecrã inteiro abrem por cima das abas.
  final rootKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      ..._firstTime(),
      ..._account(),
      ..._lesson(),
      _fade(AppRoutes.amostra, const AmostraScreen()),
      _tabs(rootKey),
    ],
  );
}

/// Primeira vez, sem conta: A00 → A06 → J02 (e o H42 no fim da lição).
List<RouteBase> _firstTime() => [
  _fade(AppRoutes.splash, const SplashScreen()),
  _fade(AppRoutes.entrada, const EntradaScreen()),
  _fade(AppRoutes.categorias, const CategoriaScreen()),
  GoRoute(
    path: AppRoutes.guardar,
    pageBuilder: (_, state) =>
        SheetPage(key: state.pageKey, child: const GuardarPerfilScreen()),
  ),
];

/// Entrar (A05 → A07 → A08) e criar perfil (A03 → A04 → H37 → A09 → H38).
List<RouteBase> _account() => [
  _fade(AppRoutes.entrar, const EntrarScreen()),
  _fade(AppRoutes.entrarNumero, const EntrarNumeroScreen()),
  _fade(AppRoutes.entrarCodigo, const CodigoEntrarScreen()),
  _fade(AppRoutes.criarPerfil, const CriarPerfilScreen()),
  _fade(AppRoutes.criarConta, const NomeNumeroScreen()),
  _fade(AppRoutes.criarCodigo, const ConfirmarNumeroScreen()),
  _fade(AppRoutes.meta, const MetaDiariaScreen()),
  _fade(AppRoutes.perfilCriado, const PerfilProntoScreen()),
];

/// A lição e os avisos, em ecrã inteiro (sem barra de navegação).
/// O B11 e o B12 não têm transição: o painel de feedback sobe sozinho.
List<RouteBase> _lesson() => [
  _fade(AppRoutes.pergunta, const PerguntaScreen()),
  _fade(AppRoutes.verdadeiroFalso, const VerdadeiroFalsoScreen()),
  _fade(AppRoutes.completar, const CompletaFraseScreen()),
  _instant(AppRoutes.certo, const CertoScreen()),
  _instant(AppRoutes.errado, const ErradoScreen()),
  _fade(AppRoutes.resultado, const LicaoCompletaScreen()),
  _fade(AppRoutes.semVidas, const SemVidasScreen()),
  _fade(AppRoutes.sequencia, const SequenciaScreen()),
];

/// As 5 abas (Trilha, Estudo, Desafios, Liga, Perfil), cada uma com a sua
/// pilha de navegação.
StatefulShellRoute _tabs(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => AppShell(navigationShell: shell),
    branches: [
      _trailTab(rootKey),
      _comingSoonTab(AppRoutes.estudo, 'Estudo'),
      _comingSoonTab(AppRoutes.desafios, 'Desafios'),
      _comingSoonTab(AppRoutes.liga, 'Liga'),
      _comingSoonTab(AppRoutes.perfil, 'Perfil'),
    ],
  );
}

/// Aba Trilha: T02, T01 ou T03 conforme o nível. O X02 abre por cima
/// das abas (sem barra de navegação).
StatefulShellBranch _trailTab(GlobalKey<NavigatorState> rootKey) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.trilha,
        pageBuilder: (_, state) => instantPage(state, const TrilhaTab()),
        routes: [
          GoRoute(
            path: AppRoutes.novoNivelSegment,
            parentNavigatorKey: rootKey,
            pageBuilder: (_, state) => fadePage(state, const NivelNovoScreen()),
          ),
        ],
      ),
    ],
  );
}

/// Ramo de uma aba com o ecrã provisório «Em breve».
StatefulShellBranch _comingSoonTab(String path, String title) {
  return StatefulShellBranch(
    routes: [_instant(path, EmBreveScreen(title: title))],
  );
}

GoRoute _fade(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => fadePage(state, screen));

GoRoute _instant(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => instantPage(state, screen));
