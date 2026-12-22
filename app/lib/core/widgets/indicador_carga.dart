import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../movimento.dart';

/// Indicador de carregamento do splash: 8 pontos em círculo, com opacidade
/// crescente, a rodar. Com movimento reduzido fica parado.
class IndicadorCarga extends StatelessWidget {
  const IndicadorCarga({super.key, this.size = 32, this.color = Cores.primary});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      child: CustomPaint(size: Size.square(size), painter: _PintorPontos(color))
          .dzAnimate(context, loop: true)
          .rotate(duration: const Duration(milliseconds: 1000)),
    );
  }
}

class _PintorPontos extends CustomPainter {
  const _PintorPontos(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Grelha 32 × 32 do SVG: raio da órbita 12, pontos de raio 3.2.
    final scale = size.width / 32;
    const center = Offset(16, 16);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final dot = center + Offset(math.cos(angle), math.sin(angle)) * 12;
      final opacity = 0.25 + 0.75 * i / 7;
      canvas.drawCircle(
        dot * scale,
        3.2 * scale,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorPontos old) => old.color != color;
}
