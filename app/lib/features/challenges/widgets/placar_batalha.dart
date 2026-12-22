import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';

/// Topo do K04: tu à esquerda, o relógio ao meio e o adversário à direita,
/// cada um com a foto de 40 dp, o nome e os pontos.
class PlacarBatalha extends StatelessWidget {
  const PlacarBatalha({
    super.key,
    required this.me,
    required this.them,
    required this.timer,
  });

  final LadoPlacar me;
  final LadoPlacar them;
  final Widget timer;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Lado(side: me),
        timer,
        _Lado(side: them, end: true),
      ],
    );
  }
}

/// Um jogador no placar.
typedef LadoPlacar = ({Widget avatar, String name, int score});

class _Lado extends StatelessWidget {
  const _Lado({required this.side, this.end = false});

  final LadoPlacar side;
  final bool end;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${side.name}, ${side.score} pontos',
      excludeSemantics: true,
      child: Row(
        textDirection: end ? TextDirection.rtl : TextDirection.ltr,
        spacing: 10,
        children: [
          side.avatar,
          Column(
            crossAxisAlignment: end
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                side.name,
                style: Tipografia.bodySmall.copyWith(
                  fontSize: 12,
                  height: 1.2,
                  color: Cores.onSurfaceVariant,
                ),
              ),
              Text(
                '${side.score}',
                style: Tipografia.title.copyWith(
                  fontSize: 26,
                  height: 1,
                  letterSpacing: -0.26,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Relógio de 56 dp: anel `surfaceContainerHigh` que se esvazia a verde e
/// os segundos que faltam ao meio.
class RelogioRonda extends StatelessWidget {
  const RelogioRonda({
    super.key,
    required this.seconds,
    required this.fraction,
  });

  /// Segundos que faltam (arredondados para cima).
  final int seconds;

  /// Parte do tempo que ainda falta (1 → 0).
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: seconds == 1 ? '1 segundo' : '$seconds segundos',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 56,
        child: CustomPaint(
          painter: _Anel(fraction),
          child: Center(
            child: Text(
              '$seconds',
              style: Tipografia.title.copyWith(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Anel extends CustomPainter {
  const _Anel(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 24);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      stroke..color = Cores.surfaceContainerHigh,
    );
    if (fraction <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0, 1),
      false,
      stroke
        ..color = Cores.primary
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Anel oldDelegate) => oldDelegate.fraction != fraction;
}
