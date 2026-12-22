import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import '../dondo.dart';

/// O Dondo + um balão com borda 2 dp `outlineVariant`.
///
/// - [DondoBubble.question]: lição (Dondo 104, balão 18/500, raio 18, seta).
/// - [DondoBubble.hint]: dica curta (Dondo 88, balão 16/500, raio 16).
///
/// O [mascot] pode vir já animado (salto, inclinação).
class DondoBubble extends StatelessWidget {
  const DondoBubble.question({
    super.key,
    required this.text,
    required this.mascot,
  }) : _hint = false;

  const DondoBubble.hint({super.key, required this.text, required this.mascot})
    : _hint = true;

  final String text;

  /// Normalmente um [Dondo] (com ou sem animação).
  final Widget mascot;
  final bool _hint;

  @override
  Widget build(BuildContext context) {
    final radius = _hint ? DzRadius.l : 18.0;
    final bubble = Container(
      margin: EdgeInsets.only(bottom: _hint ? 18 : 22),
      // Padding do HTML menos a borda de 2 dp (lá é uma sombra inset).
      padding: _hint
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DzColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: DzColors.outlineVariant, width: 2),
      ),
      child: Text(
        text,
        style: _hint
            ? DzText.bodyLarge.copyWith(height: 1.25, color: DzColors.onSurface)
            : DzText.question.copyWith(color: DzColors.onSurface),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: _hint ? 6 : 8,
      children: [
        mascot,
        Flexible(
          child: _hint
              ? bubble
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    bubble,
                    const Positioned(left: -9, bottom: 38, child: _Tail()),
                  ],
                ),
        ),
      ],
    );
  }
}

/// A seta do balão: um quadrado de 16 dp rodado 45° com borda à esquerda e
/// em baixo (o `<span>` rodado dos HTML).
class _Tail extends StatelessWidget {
  const _Tail();

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: DzColors.outlineVariant, width: 2);
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(
          color: DzColors.surface,
          border: Border(left: side, bottom: side),
        ),
      ),
    );
  }
}

/// Atalho para o Dondo do tamanho certo em cada variante.
extension DondoBubbleSizes on DondoPose {
  Dondo get inQuestion => Dondo(this, size: DzSizes.mascotInQuestion);
  Dondo get inHint => Dondo(this, size: 88);
}
