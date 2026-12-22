import 'package:flutter/widgets.dart';

/// Superfície «3D» da Dondza (`tokens.json → elevation.pressable3D`).
///
/// Reproduz o CSS `box-shadow: inset 0 0 0 Wpx borda, inset 0 -Dpx 0 0 base`:
/// uma borda por dentro e uma faixa mais escura em baixo. Usada nas opções de
/// resposta, nós da trilha, cartões e botões.
class Caixa3D extends StatelessWidget {
  const Caixa3D({
    super.key,
    required this.child,
    required this.color,
    this.borderColor,
    this.borderWidth = 2,
    this.baseColor,
    this.depth = 4,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.height,
    this.width,
  });

  final Widget child;
  final Color color;

  /// `null` = sem borda.
  final Color? borderColor;
  final double borderWidth;

  /// `null` = sem base 3D.
  final Color? baseColor;
  final double depth;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PintorCaixa3D(
        color: color,
        borderColor: borderColor,
        borderWidth: borderWidth,
        baseColor: baseColor,
        depth: depth,
        radius: radius,
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _PintorCaixa3D extends CustomPainter {
  const _PintorCaixa3D({
    required this.color,
    required this.borderColor,
    required this.borderWidth,
    required this.baseColor,
    required this.depth,
    required this.radius,
  });

  final Color color;
  final Color? borderColor;
  final double borderWidth;
  final Color? baseColor;
  final double depth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(shape, Paint()..color = color);

    // As sombras «inset» do CSS ficam por dentro da forma.
    canvas.save();
    canvas.clipRRect(shape);
    if (baseColor case final base?) {
      // A base é a forma menos a mesma forma subida [depth] dp: uma meia-lua
      // que acompanha a curva dos cantos, como no CSS.
      final crescent = Path.combine(
        PathOperation.difference,
        Path()..addRRect(shape),
        Path()..addRRect(shape.shift(Offset(0, -depth))),
      );
      canvas.drawPath(crescent, Paint()..color = base);
    }
    if (borderColor case final border?) {
      final inset = shape.deflate(borderWidth / 2);
      canvas.drawRRect(
        inset,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..color = border,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorCaixa3D old) =>
      old.color != color ||
      old.borderColor != borderColor ||
      old.borderWidth != borderWidth ||
      old.baseColor != baseColor ||
      old.depth != depth ||
      old.radius != radius;
}
