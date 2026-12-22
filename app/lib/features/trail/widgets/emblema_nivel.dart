import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/widgets/componentes.dart';

/// O número do nível novo num losango laranja de 116 dp, com anel de
/// 10 dp; entra a crescer (`.pop2`).
class EmblemaNivel extends StatelessWidget {
  const EmblemaNivel({super.key, required this.number});

  final int number;

  static const size = 116.0;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(30);
    return Transform.rotate(
      angle: math.pi / 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: const [
            BoxShadow(color: Cores.accentPale, spreadRadius: 10),
          ],
        ),
        child: Caixa3D(
          width: size,
          height: size,
          radius: 30,
          color: Cores.accent,
          baseColor: Cores.accentDark,
          depth: 10,
          child: Center(
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Text(
                '$number',
                style: const TextStyle(
                  fontFamily: Tipografia.family,
                  fontSize: 50,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1,
                  color: Cores.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    ).dzAnimate(context).dzPop2();
  }
}

/// Os 12 raios à volta do losango, a rodar devagar (`.spin`, 18 s).
class RaiosNivel extends StatelessWidget {
  const RaiosNivel({super.key});

  /// Comprimento de cada raio (do centro para fora).
  static const length = 190.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child:
          const SizedBox.square(
                dimension: length * 2,
                child: CustomPaint(painter: _PintorRaios()),
              )
              .dzAnimate(context, loop: true)
              .custom(
                duration: const Duration(seconds: 18),
                builder: (_, t, child) =>
                    Transform.rotate(angle: 2 * math.pi * t, child: child),
              ),
    );
  }
}

class _PintorRaios extends CustomPainter {
  const _PintorRaios();

  @override
  void paint(Canvas canvas, Size size) {
    const length = RaiosNivel.length;
    // Transparente na ponta, `accentContainerHigh` a 60 % junto ao centro.
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00FED7AA), Color(0x99FED7AA)],
      ).createShader(const Rect.fromLTWH(-8, -length, 16, length));

    canvas.translate(size.width / 2, size.height / 2);
    for (var i = 0; i < 12; i++) {
      canvas.drawRect(const Rect.fromLTWH(-8, -length, 16, length), paint);
      canvas.rotate(math.pi / 6);
    }
  }

  @override
  bool shouldRepaint(_PintorRaios old) => false;
}
