import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import '../dondo.dart';

/// O Dondo + um balão com borda 2 dp `outlineVariant`.
///
/// - [BalaoDondo.question]: lição (Dondo 104, balão 18/500, raio 18, seta).
/// - [BalaoDondo.hint]: dica curta (Dondo 88, balão 16/500, raio 16).
///
/// O [mascot] pode vir já animado (salto, inclinação).
class BalaoDondo extends StatelessWidget {
  const BalaoDondo.question({
    super.key,
    required this.text,
    required this.mascot,
  }) : _hint = false;

  const BalaoDondo.hint({super.key, required this.text, required this.mascot})
    : _hint = true;

  final String text;

  /// Normalmente um [Dondo] (com ou sem animação).
  final Widget mascot;
  final bool _hint;

  @override
  Widget build(BuildContext context) {
    final radius = _hint ? Raios.l : 18.0;
    final bubble = Container(
      margin: EdgeInsets.only(bottom: _hint ? 18 : 22),
      // Padding do HTML menos a borda de 2 dp (lá é uma sombra inset).
      padding: _hint
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Cores.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Cores.outlineVariant, width: 2),
      ),
      child: Text(
        text,
        style: _hint
            ? Tipografia.bodyLarge.copyWith(
                height: 1.25,
                color: Cores.onSurface,
              )
            : Tipografia.question.copyWith(color: Cores.onSurface),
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
                    const Positioned(left: -9, bottom: 38, child: _Bico()),
                  ],
                ),
        ),
      ],
    );
  }
}

/// A seta do balão: um quadrado de 16 dp rodado 45° com borda à esquerda e
/// em baixo (o `<span>` rodado dos HTML).
class _Bico extends StatelessWidget {
  const _Bico();

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: Cores.outlineVariant, width: 2);
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(
          color: Cores.surface,
          border: Border(left: side, bottom: side),
        ),
      ),
    );
  }
}

/// Atalho para o Dondo do tamanho certo em cada variante.
extension TamanhosBalao on PoseDondo {
  Dondo get inQuestion => Dondo(this, size: Tamanhos.mascotInQuestion);
  Dondo get inHint => Dondo(this, size: 88);
}
