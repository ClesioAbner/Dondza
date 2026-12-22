import 'package:go_router/go_router.dart';

import '../features/sample/amostra_screen.dart';
import 'routes.dart';

/// Navegação da app.
final appRouter = GoRouter(
  initialLocation: AppRoutes.amostra,
  routes: [
    GoRoute(path: AppRoutes.amostra, builder: (_, _) => const AmostraScreen()),
  ],
);
