import 'package:flutter/widgets.dart';

import '../../../core/movimento.dart';

/// O caminho tracejado entre os nós: traço de 10 dp com pontas redondas,
/// 2 dp desenhados e 22 de intervalo. Os pontos andam ao longo do caminho
/// (`.dash`: 48 dp em 2.6 s, em ciclo).
class CaminhoTrilha extends StatelessWidget {
  const CaminhoTrilha({super.key, required this.points, required this.color});

  /// Os pontos por onde passa, em curvas suaves (como no SVG).
  final List<Offset> points;
  final Color color;

  static const _cycle = Duration(milliseconds: 2600);
  static const _travel = 48.0;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand()
        .dzAnimate(context, loop: true)
        .custom(
          duration: _cycle,
          builder: (_, t, _) => CustomPaint(
            painter: _PintorTracejado(
              points: points,
              color: color,
              phase: _travel * t,
            ),
          ),
        );
  }
}

class _PintorTracejado extends CustomPainter {
  const _PintorTracejado({
    required this.points,
    required this.color,
    required this.phase,
  });

  final List<Offset> points;
  final Color color;

  /// Quanto o tracejado já andou ao longo do caminho.
  final double phase;

  static const _dash = 2.0;
  static const _gap = 22.0;

  /// Curva igual à dos HTML: `C x0 meio, x1 meio, x1 y1`.
  Path get _path {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final (a, b) = (points[i - 1], points[i]);
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    const period = _dash + _gap;

    for (final metric in _path.computeMetrics()) {
      // Começa um período antes para o primeiro ponto entrar suavemente.
      for (var d = phase % period - period; d < metric.length; d += period) {
        final start = d.clamp(0.0, metric.length);
        final end = (d + _dash).clamp(0.0, metric.length);
        if (end > start) canvas.drawPath(metric.extractPath(start, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorTracejado old) =>
      old.phase != phase || old.color != color || old.points != points;
}
