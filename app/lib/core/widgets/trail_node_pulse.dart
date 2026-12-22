import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../motion.dart';

/// Anel fixo de 7 dp + pulso do nó atual da trilha
/// (`currentNodePulse`: anel de 0 a 20 dp em 1.8 s, em ciclo).
class TrailNodePulse extends StatelessWidget {
  const TrailNodePulse({
    super.key,
    required this.child,
    required this.radius,
    required this.ringColor,
    required this.pulseColor,
  });

  final Widget child;
  final double radius;

  /// Anel fixo de 7 dp à volta do nó.
  final Color ringColor;

  /// Cor do pulso (verde, ou laranja no Difícil).
  final Color pulseColor;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final pulse = const SizedBox.expand()
        .dzAnimate(context, loop: true)
        .custom(
          duration: DzMotion.currentNodePulse,
          builder: (_, t, _) {
            // Como o CSS: cresce até 70 % do ciclo e depois fica invisível.
            final v = DzCurves.easeOut.transform((t / 0.7).clamp(0.0, 1.0));
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: shape,
                boxShadow: [
                  BoxShadow(
                    color: pulseColor.withValues(alpha: 0.5 * (1 - v)),
                    spreadRadius: 20 * v,
                  ),
                ],
              ),
            );
          },
        );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: pulse),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: [BoxShadow(color: ringColor, spreadRadius: 7)],
          ),
          child: child,
        ),
      ],
    );
  }
}
