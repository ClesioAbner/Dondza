/// Efeitos do Dondo e dos elementos em ciclo da trilha.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/tokens.dart';
import 'keyframes.dart';

extension DzMascotEffects on Animate {
  /// `.mjump`: sobe 16 dp e assenta com squash 1.04/0.95
  /// (700 ms, atraso 100, origem em baixo ao centro).
  Animate dzJump() => custom(
    delay: DzMotion.mascotJumpDelay,
    duration: DzMotion.mascotJump,
    builder: (_, t, child) {
      const ease = DzCurves.easeOut;
      final lift = keyframes(const [(0, 0), (0.35, -16), (0.55, 0)], t, ease);
      final sx = keyframes(
        const [(0, 1), (0.35, 1.04), (0.55, 1.04), (1, 1)],
        t,
        ease,
      );
      final sy = keyframes(
        const [(0, 1), (0.35, 1.04), (0.55, 0.95), (1, 1)],
        t,
        ease,
      );
      return Transform.translate(
        offset: Offset(0, lift),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(sx, sy, 1),
          child: child,
        ),
      );
    },
  );

  /// `.mtilt`: inclina -7° → 4° → 0 (700 ms, atraso 150).
  Animate dzTilt() => custom(
    delay: DzMotion.mascotTiltDelay,
    duration: DzMotion.mascotTilt,
    builder: (_, t, child) {
      const keys = [(0.0, 0.0), (0.3, -7.0), (0.6, 4.0), (1.0, 0.0)];
      final degrees = keyframes(keys, t, DzCurves.easeInOut);
      return Transform.rotate(
        alignment: Alignment.bottomCenter,
        angle: degrees * math.pi / 180,
        child: child,
      );
    },
  );

  /// `.bob` (em ciclo): sobe e desce 6 dp (1.6 s).
  Animate dzBob() => custom(
    duration: DzMotion.mascotIdle,
    builder: (_, t, child) {
      const keys = [(0.0, 0.0), (0.5, -6.0), (1.0, 0.0)];
      final y = keyframes(keys, t, DzCurves.easeInOut);
      return Transform.translate(offset: Offset(0, y), child: child);
    },
  );

  /// `.breathe` (em ciclo): o Dondo respira no ecrã sem vidas (3.2 s).
  Animate dzBreathe() => custom(
    duration: const Duration(milliseconds: 3200),
    builder: (_, t, child) {
      const keys = [(0.0, 0.0), (0.5, 1.0), (1.0, 0.0)];
      final v = keyframes(keys, t, DzCurves.easeInOut);
      return Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.diagonal3Values(1 + 0.03 * v, 1 - 0.03 * v, 1),
        child: child,
      );
    },
  );

  /// `.zz` (em ciclo): um «z» sobe e desaparece (2.6 s).
  Animate dzSnore() => custom(
    duration: const Duration(milliseconds: 2600),
    builder: (_, t, child) {
      final v = DzCurves.easeOut.transform(t);
      return Opacity(
        opacity: keyframes(const [(0, 0), (0.3, 1), (1, 0)], t),
        child: Transform.translate(
          offset: Offset(18 * v, -34 * v),
          child: Transform.scale(scale: 0.6 + 0.55 * v, child: child),
        ),
      );
    },
  );
}
