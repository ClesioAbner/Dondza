import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../design/design.dart';

/// Splash: o laranja da Dondza, «Dondza» em grande e o Dondo a acenar, a
/// sair por baixo do ecrã. Continua o splash do sistema (o mesmo laranja e
/// o mesmo Dondo). Passa sozinho (ou ao tocar): para o Início com sessão,
/// para a Capa sem ela.
class EcraSplash extends ConsumerStatefulWidget {
  const EcraSplash({super.key});

  /// O bastante para o Dondo entrar e acenar uma vez.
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

  static const _atrasoDondo = Duration(milliseconds: 250);

  /// Onde começa «Dondza», em fracção da altura (como na referência).
  static const _topoPalavra = 0.19;

  /// O Dondo: 480 num ecrã de 852, menos em ecrãs baixos, para não tapar
  /// a palavra; os pés ficam um pouco abaixo da borda.
  static const _dondoMaximo = 480.0;
  static const _dondoFraccao = 0.56;
  static const _abaixoDaBorda = 21.0;

  @override
  Widget build(BuildContext context) {
    final altura = MediaQuery.sizeOf(context).height;
    final dondo = math.min(_dondoMaximo, altura * _dondoFraccao);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Cor.laranja,
        body: Tocavel(
          onTap: _seguir,
          rotulo: 'Dondza. Continuar',
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.15),
                radius: 0.9,
                colors: CorExtra.splashLaranja,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -_abaixoDaBorda,
                  height: dondo,
                  child: OverflowBox(
                    maxWidth: dondo,
                    child: DondoReaccao(
                      EstadoDondo.recebe,
                      tamanho: dondo,
                      adormecerApos: null,
                    ),
                  ).entrar(context, atraso: _atrasoDondo),
                ),
                Positioned(
                  left: Margem.ecra,
                  right: Margem.ecra,
                  top: altura * _topoPalavra,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PalavraDondza(tamanho: 104),
                  ).surgir(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
