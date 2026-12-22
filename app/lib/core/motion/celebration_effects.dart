/// Efeitos de entrada e celebração (B13, X01, X02).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/tokens.dart';
import 'keyframes.dart';

extension DzCelebrationEffects on Animate {
  /// `.up`: aparece a subir 14 dp (600 ms).
  Animate dzUp() => custom(
    duration: DzMotion.celebration,
    builder: (_, t, child) {
      final v = DzCurves.up.transform(t);
      return Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - v)),
          child: child,
        ),
      );
    },
  );

  /// `.ignite`: a chama escala 0.3 → 1.3 → 1 (600 ms, atraso 1200).
  Animate dzIgnite() => custom(
    delay: DzMotion.streakIgniteDelay,
    duration: DzMotion.streakIgnite,
    builder: (_, t, child) {
      const scales = [(0.0, 0.3), (0.6, 1.3), (1.0, 1.0)];
      return Opacity(
        opacity: keyframes(const [(0, 0), (0.6, 1)], t),
        child: Transform.scale(
          scale: keyframes(scales, t, DzMotion.spring),
          child: child,
        ),
      );
    },
  );

  /// `.pop2`: entra a crescer de 0.4 a 1 (600 ms, spring).
  Animate dzPop2() => custom(
    duration: DzMotion.celebration,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: Transform.scale(
        scale: 0.4 + 0.6 * DzMotion.spring.transform(t),
        child: child,
      ),
    ),
  );

  /// `.fill`: a barra de progresso enche-se da esquerda (1 s).
  Animate dzFill() => custom(
    duration: const Duration(seconds: 1),
    builder: (_, t, child) => Transform(
      alignment: Alignment.centerLeft,
      transform: Matrix4.diagonal3Values(DzCurves.up.transform(t), 1, 1),
      child: child,
    ),
  );
}
