import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/motion/animar.dart';
import '../../../core/motion/efeitos_mascote.dart';
import '../domain/pessoa.dart';
import 'avatar_pessoa.dart';

/// Radar de 300 dp do K02: dois círculos, a própria pessoa no meio e quem
/// está por perto a flutuar à volta.
class RadarProcura extends StatelessWidget {
  const RadarProcura({super.key, required this.nearby});

  /// Até 4 pessoas, nos lugares do design.
  final List<Pessoa> nearby;

  /// Posição (canto superior esquerdo) e tamanho de cada pessoa à volta.
  static const _slots = [
    (Offset(210, 24), 40.0),
    (Offset(6, 180), 36.0),
    (Offset(236, 214), 44.0),
    (Offset(56, 20), 32.0),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 300,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Circulos())),
            const Positioned(
              left: 102,
              top: 102,
              child: AvatarEu(
                size: 96,
                ring: Cores.secondaryContainer,
                ringWidth: 6,
              ),
            ),
            for (final (i, person) in nearby.take(_slots.length).indexed)
              Positioned(
                left: _slots[i].$1.dx,
                top: _slots[i].$1.dy,
                child:
                    Opacity(
                          opacity: 0.9,
                          child: AvatarPessoa(
                            person,
                            size: _slots[i].$2,
                            ring: Cores.surface,
                          ),
                        )
                        .dzAnimate(
                          context,
                          loop: true,
                          delay: Duration(milliseconds: 300 * i),
                        )
                        .dzBob(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Círculo tracejado `outlineVariant` (raio 146, traço 4 e espaço 8) e
/// círculo `secondaryContainer` de 2 dp (raio 104).
class _Circulos extends CustomPainter {
  const _Circulos();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      104,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Cores.secondaryContainer,
    );
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..color = Cores.outlineVariant;
    const radius = 146.0;
    const step = 4.0 + 8.0;
    final count = (2 * math.pi * radius / step).floor();
    for (var i = 0; i < count; i++) {
      final start = i * step / radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        4 / radius,
        false,
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(_Circulos oldDelegate) => false;
}
