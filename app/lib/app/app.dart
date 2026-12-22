import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'routes.dart';
import 'theme.dart';

/// Raiz da app Dondza.
class DondzaApp extends StatefulWidget {
  const DondzaApp({super.key, this.initialLocation = AppRoutes.splash});

  /// Primeiro ecrã (os testes podem abrir a app noutro sítio).
  final String initialLocation;

  @override
  State<DondzaApp> createState() => _DondzaAppState();
}

class _DondzaAppState extends State<DondzaApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dondza',
      debugShowCheckedModeBanner: false,
      theme: buildDondzaTheme(),
      routerConfig: _router,
    );
  }
}
