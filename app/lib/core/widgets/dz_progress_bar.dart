import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../motion.dart';

/// Barra de progresso arredondada que anima até ao [value] (0–1).
///
/// Lição: 14 dp, fundo `surfaceContainerHigh`. Cartão da unidade: 6 dp.
class DzProgressBar extends StatelessWidget {
  const DzProgressBar({
    super.key,
    required this.value,
    this.height = 14,
    this.trackColor = DzColors.surfaceContainerHigh,
    this.fillColor = DzColors.primary,
    this.duration = const Duration(milliseconds: 1000),
  });

  final double value;
  final double height;
  final Color trackColor;
  final Color fillColor;

  /// `.fill`: 1 s na trilha; mais curto na lição.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value.clamp(0.0, 1.0)),
          duration: context.reduceMotion ? Duration.zero : duration,
          curve: DzCurves.up,
          builder: (_, v, _) => FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(color: fillColor, borderRadius: radius),
            ),
          ),
        ),
      ),
    );
  }
}
