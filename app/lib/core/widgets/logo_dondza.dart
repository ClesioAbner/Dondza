import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../movimento.dart';

/// O logótipo da Dondza: um «D» com três degraus a subir.
///
/// Com [animated], os degraus crescem de baixo como no splash (`.step`):
/// atrasos de 0.5, 0.65 e 0.8 s, 0.7 s cada.
class LogoDondza extends StatefulWidget {
  const LogoDondza({
    super.key,
    required this.size,
    this.barColor = Cores.onPrimary,
    this.letterColor = Cores.onPrimary,
    this.background = Cores.primary,
    this.animated = false,
  });

  final double size;

  /// Branco no splash (A00), laranja na entrada (A06).
  final Color barColor;

  /// Cor do «D». Na medalha do E22 é laranja, sem fundo.
  final Color letterColor;

  /// Quadrado verde por trás; `null` desenha só o «D» e os degraus.
  final Color? background;
  final bool animated;

  @override
  State<LogoDondza> createState() => _EstadoLogo();
}

class _EstadoLogo extends State<LogoDondza>
    with SingleTickerProviderStateMixin {
  static const _delays = [0.5, 0.65, 0.8];
  static const _barSeconds = 0.7;
  static const _total = Duration(milliseconds: 1500);

  late final _controller = AnimationController(vsync: this, duration: _total);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animated || context.reduceMotion) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Escala vertical (0–1) de cada degrau no instante atual.
  List<double> get _barScales {
    final seconds = _controller.value * _total.inMilliseconds / 1000;
    return [
      for (final delay in _delays)
        Movimento.out.transform(
          ((seconds - delay) / _barSeconds).clamp(0.0, 1.0),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DONDZA',
      image: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _PintorLogo(
            barColor: widget.barColor,
            letterColor: widget.letterColor,
            background: widget.background,
            barScales: _barScales,
          ),
        ),
      ),
    );
  }
}

/// Desenha o logótipo na grelha 64 × 64 do SVG original.
class _PintorLogo extends CustomPainter {
  _PintorLogo({
    required this.barColor,
    required this.letterColor,
    required this.background,
    required this.barScales,
  });

  final Color barColor;
  final Color letterColor;
  final Color? background;
  final List<double> barScales;

  /// Degraus (x, y, altura): 4 de largura, base comum em y = 40.
  static const _bars = [
    (26.5, 33.0, 7.0),
    (32.0, 28.0, 12.0),
    (37.5, 23.0, 17.0),
  ];

  static final _letterD = Path()
    ..moveTo(18, 14)
    ..lineTo(33, 14)
    ..arcToPoint(const Offset(33, 50), radius: const Radius.circular(18))
    ..lineTo(18, 50)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    if (background case final background?) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, 64, 64, const Radius.circular(17.5)),
        Paint()..color = background,
      );
    }
    canvas.drawPath(
      _letterD,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeJoin = StrokeJoin.round
        ..color = letterColor,
    );
    final paint = Paint()..color = barColor;
    for (var i = 0; i < _bars.length; i++) {
      final (x, y, height) = _bars[i];
      final visible = height * barScales[i];
      if (visible <= 0) continue;
      final top = y + height - visible;
      canvas.drawRRect(
        RRect.fromLTRBR(x, top, x + 4, y + height, const Radius.circular(2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorLogo old) => true;
}
