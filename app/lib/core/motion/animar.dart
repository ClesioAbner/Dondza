/// Base das animações: keyframes ao estilo CSS e movimento reduzido.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Curvas CSS padrão (`ease-out`, `ease-in-out`) e a curva do `.up`.
abstract final class Curvas {
  static const easeOut = Cubic(0.0, 0.0, 0.58, 1.0);
  static const easeInOut = Cubic(0.42, 0.0, 0.58, 1.0);
  static const up = Cubic(0.2, 0.7, 0.2, 1);
}

/// Um keyframe: posição no tempo (0–1) e valor.
typedef QuadroChave = (double at, double value);

/// Interpola [keys] em [t]. Como no CSS, a [curve] aplica-se dentro de cada
/// intervalo entre dois keyframes (e não à animação inteira).
double keyframes(
  List<QuadroChave> keys,
  double t, [
  Curve curve = Curves.linear,
]) {
  if (t <= keys.first.$1) return keys.first.$2;
  for (var i = 1; i < keys.length; i++) {
    final (a, va) = keys[i - 1];
    final (b, vb) = keys[i];
    if (t <= b) {
      final local = curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
      return va + (vb - va) * local;
    }
  }
  return keys.last.$2;
}

/// Atalho para saber se o sistema pede movimento reduzido.
extension MovimentoReduzido on BuildContext {
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

extension Animar on Widget {
  /// Começa uma cadeia de efeitos que respeita o movimento reduzido:
  /// nesse caso mostra logo o estado final (ou o de repouso, se [loop]).
  /// [delay] atrasa só o primeiro ciclo (como `animation-delay` no CSS).
  /// [rest] é o ponto (0–1) do ciclo mostrado, parado, com movimento
  /// reduzido (ex.: os «z» do X03 ficam visíveis).
  Animate dzAnimate(
    BuildContext context, {
    Key? key,
    bool loop = false,
    Duration delay = Duration.zero,
    double rest = 0,
  }) {
    if (context.reduceMotion) {
      return animate(key: key, autoPlay: false, value: loop ? rest : 1);
    }
    return animate(
      key: key,
      delay: delay,
      onPlay: loop ? (c) => c.repeat() : null,
    );
  }
}
