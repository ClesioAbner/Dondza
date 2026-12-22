import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';

/// Etiqueta «COMEÇAR» por cima do nó atual, com a seta para baixo.
/// Sobe e desce 6 dp (`.bob`, 1.6 s).
class StartLabel extends StatelessWidget {
  const StartLabel({super.key, required this.color});

  /// Verde, ou laranja no Difícil.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: -5,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: SizedBox.square(
                dimension: 10,
                child: ColoredBox(color: color),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'COMEÇAR',
              style: TextStyle(
                fontFamily: DzText.family,
                fontSize: 13,
                height: 1.2,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.78,
                color: DzColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    ).dzAnimate(context, loop: true).dzBob();
  }
}
