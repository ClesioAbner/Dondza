import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../design/design.dart';

/// Splash: o símbolo, «dondza» e «Um degrau de cada vez.». Passa sozinho
/// quando a animação acaba (ou ao tocar): para o Início com sessão, para a
/// Capa sem ela.
class EcraSplash extends ConsumerStatefulWidget {
  const EcraSplash({super.key});

  /// O tempo das animações dos HTML (a última entra aos 0,7 s e dura 0,55 s)
  /// e um pouco para se ler.
  static const espera = Duration(milliseconds: 1800);

  @override
  ConsumerState<EcraSplash> createState() => _EstadoSplash();
}

class _EstadoSplash extends ConsumerState<EcraSplash> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(EcraSplash.espera, _seguir);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _seguir() {
    _timer?.cancel();
    if (!mounted) return;
    final comSessao = ref.read(contaProvider).signedIn;
    context.go(comSessao ? Rotas.inicio : Rotas.capa);
  }

  static const _atrasoPalavra = Duration(milliseconds: 500);
  static const _atrasoFrase = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CorExtra.branco,
      body: Tocavel(
        onTap: _seguir,
        rotulo: 'Continuar',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox.expand(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SimboloDondza(tamanho: 112).surgir(context),
                  // 18 de intervalo e 4 da linha onde o HTML põe o símbolo.
                  const SizedBox(height: 22),
                  const PalavraDondza(tamanho: 42)
                      .entrar(context, atraso: _atrasoPalavra),
                  const SizedBox(height: 18),
                  Text(
                    'Um degrau de cada vez.',
                    style: Letra.corpo.copyWith(height: Letra.alturaNormal),
                  ).entrar(context, atraso: _atrasoFrase),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
