import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/conta/controlador_conta.dart';
import '../core/definicoes/definicoes.dart';
import '../core/definicoes/repositorio_definicoes.dart';
import '../design/cores_tema.dart';
import '../design/tema.dart';
import '../features/avisos/controlador_avisos.dart';
import '../features/entrada/capa_screen.dart';
import '../features/entrada/entrada_dondza.dart';
import '../features/lembretes/controlador_lembretes.dart';
import 'navegacao.dart';
import 'rotas.dart';
import 'scroll_dondza.dart';

/// Raiz da app Dondza.
class DondzaApp extends ConsumerStatefulWidget {
  const DondzaApp({super.key, this.initialLocation = Rotas.raiz});

  /// Primeiro ecrã (os testes podem abrir a app noutro sítio). Só a raiz
  /// (o arranque a frio) mostra a entrada animada.
  final String initialLocation;

  @override
  ConsumerState<DondzaApp> createState() => _EstadoApp();
}

class _EstadoApp extends ConsumerState<DondzaApp> {
  late final GoRouter _router = criarNavegacao(
    inicio: widget.initialLocation,
    entrou: () => ref.read(contaProvider).entrou,
  );

  /// Quem já tem sessão vê a entrada rápida. A sessão já foi lida em
  /// `main`, antes do primeiro fotograma.
  late final bool _rapida = ref.read(contaProvider).entrou;

  /// Os avisos do telemóvel, sempre em dia; «Marrar agora» abre o passo.
  late final _lembretes = SincroniaLembretes(ref, abrir: _router.go);

  /// O `estado.json`: a manutenção e a versão nova abrem por cima.
  late final _avisos = SincroniaAvisos(
    ref,
    abrir: (rota) => _router.push(rota),
    ondeEsta: () => _router.state.uri.path,
  );

  static final _temaClaro = temaDondza();
  static final _temaEscuro = temaDondza(CoresDondza.escuro);

  /// O trabalho do arranque: sem sessão, a fotografia da Capa fica pronta
  /// durante a entrada.
  Future<void> _preparar(BuildContext context) => _rapida
      ? Future.value()
      : precacheImage(AssetImage(EcraCapa.fotografia), context);

  @override
  void initState() {
    super.initState();
    _lembretes.iniciar();
    _avisos.iniciar();
  }

  @override
  void dispose() {
    _lembretes.dispose();
    _avisos.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dondza',
      debugShowCheckedModeBanner: false,
      theme: _temaClaro,
      darkTheme: _temaEscuro,
      themeMode: switch (ref.watch(definicoesProvider.select((d) => d.tema))) {
        EscolhaTema.claro => ThemeMode.light,
        EscolhaTema.escuro => ThemeMode.dark,
        EscolhaTema.automatico => ThemeMode.system,
      },
      scrollBehavior: const ScrollDondza(),
      routerConfig: _router,
      // A barra de estado: letra escura no tema claro, clara no escuro. Os
      // ecrãs escuros (entrada, Capa, entrar, Perfil) põem a sua clara por
      // cima; ao sair deles, volta esta.
      builder: (context, child) {
        final app = AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.escuro
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child ?? const SizedBox.shrink(),
        );
        if (widget.initialLocation != Rotas.raiz) return app;
        return EntradaDondza(rapida: _rapida, preparar: _preparar, child: app);
      },
    );
  }
}
