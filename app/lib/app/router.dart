import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/a00_splash_screen.dart';
import '../features/sample/amostra_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/em_breve_screen.dart';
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
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (_, state) => fadePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.amostra,
        pageBuilder: (_, state) => fadePage(state, const AmostraScreen()),
      ),
      _tabs(),
    ],
  );
}

/// As 5 abas (Trilha, Estudo, Desafios, Liga, Perfil), cada uma com a sua
/// pilha de navegação.
StatefulShellRoute _tabs() {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => AppShell(navigationShell: shell),
    branches: [
      _comingSoonTab(AppRoutes.trilha, 'Trilha'),
      _comingSoonTab(AppRoutes.estudo, 'Estudo'),
      _comingSoonTab(AppRoutes.desafios, 'Desafios'),
      _comingSoonTab(AppRoutes.liga, 'Liga'),
      _comingSoonTab(AppRoutes.perfil, 'Perfil'),
    ],
  );
}

/// Ramo de uma aba com o ecrã provisório «Em breve».
StatefulShellBranch _comingSoonTab(String path, String title) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        pageBuilder: (_, state) =>
            instantPage(state, EmBreveScreen(title: title)),
      ),
    ],
  );
}
