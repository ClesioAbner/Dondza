/// Efeitos da resposta na lição (B11, B12): painel, visto, tremor, vida.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/tokens.dart';
import 'keyframes.dart';

extension DzFeedbackEffects on Animate {
  /// `.sheet`: o painel sobe de baixo (320 ms, curva out).
  Animate dzSheetIn() => slideY(
    begin: 1,
    end: 0,
    duration: DzMotion.feedbackSheet,
    curve: DzMotion.out,
  );

  /// `.okpop`: o ícone escala 0 → 1.2 → 1 (400 ms, atraso 200, spring).
  Animate dzPop() => custom(
    delay: DzMotion.correctIconDelay,
    duration: DzMotion.correctIcon,
    builder: (_, t, child) => Transform.scale(
      scale: keyframes(const [(0, 0), (0.6, 1.2), (1, 1)], t, DzMotion.spring),
      child: child,
    ),
  );

  /// `.shake`: tremor horizontal -8, 7, -5, 3, 0 dp (420 ms).
  Animate dzShake() => custom(
    duration: DzMotion.wrongOption,
    builder: (_, t, child) {
      const keys = [(0.0, 0.0), (0.2, -8.0), (0.4, 7.0), (0.6, -5.0)];
      final x = keyframes([...keys, (0.8, 3), (1, 0)], t, DzMotion.shake);
      return Transform.translate(offset: Offset(x, 0), child: child);
    },
  );

  /// `.okring`: anel verde que se expande e desaparece (600 ms).
  Animate dzOkRing({required double radius, required Color color}) => custom(
    duration: DzMotion.correctOption,
    builder: (_, t, child) {
      final v = DzCurves.easeOut.transform(t);
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius + 2 * v),
          border: Border.all(
            color: color.withValues(alpha: 0.4 * (1 - v)),
            width: 12 * v,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: child,
      );
    },
  );

  /// `.rise2`: «+10 XP» sobe 8 dp e aparece (400 ms, atraso 300).
  Animate dzRise() => custom(
    delay: const Duration(milliseconds: 300),
    duration: const Duration(milliseconds: 400),
    builder: (_, t, child) {
      final v = DzCurves.easeOut.transform(t);
      return Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - v)),
          child: child,
        ),
      );
    },
  );

  /// `.hlose`: o coração sobe 24 dp, cresce 1.5× e desaparece
  /// (700 ms, atraso 250).
  Animate dzHeartLost() => custom(
    delay: DzMotion.heartLostDelay,
    duration: DzMotion.heartLost,
    builder: (_, t, child) {
      final v = DzCurves.easeOut.transform(t);
      return Opacity(
        opacity: 1 - v,
        child: Transform.translate(
          offset: Offset(0, -24 * v),
          child: Transform.scale(scale: 1 + 0.5 * v, child: child),
        ),
      );
    },
  );
}
