import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/account/controlador_conta.dart';
import 'aparencia.dart';
import 'navegacao.dart';
import 'rotas.dart';
import 'scroll_dondza.dart';

/// Raiz da app Dondza.
class DondzaApp extends ConsumerStatefulWidget {
  const DondzaApp({super.key, this.initialLocation = Rotas.splash});

  /// Primeiro ecrã (os testes podem abrir a app noutro sítio).
  final String initialLocation;

  @override
  ConsumerState<DondzaApp> createState() => _EstadoApp();
}

class _EstadoApp extends ConsumerState<DondzaApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
    signedIn: () => ref.read(contaProvider).signedIn,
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
      scrollBehavior: const ScrollDondza(),
      routerConfig: _router,
    );
  }
}
