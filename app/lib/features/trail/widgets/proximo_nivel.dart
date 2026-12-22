import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/nivel_trilha.dart';
import '../../../core/widgets/componentes.dart';

/// Cartão «A SEGUIR» no fim da trilha: o nível seguinte, ainda fechado.
/// O cadeado tem a forma dos nós desse nível (quadrado ou losango).
class ProximoNivel extends StatelessWidget {
  const ProximoNivel({
    super.key,
    required this.next,
    required this.remaining,
    required this.onTap,
  });

  /// O nível que abre a seguir.
  final NivelTrilha next;

  /// Passos que faltam no nível atual (lições e teste final).
  final int remaining;
  final VoidCallback onTap;

  /// Texto por baixo do título, como nos designs.
  String get _message => switch (next) {
    NivelTrilha.dificil =>
      '${remaining == 1 ? 'Falta 1 lição' : 'Faltam $remaining lições'}. '
          'Perguntas de exame e 2× XP.',
    _ =>
      'Termina o ${NivelTrilha.values[next.number - 2].label} '
          'para abrir o próximo caminho.',
  };

  @override
  Widget build(BuildContext context) {
    final color = next == NivelTrilha.dificil ? Cores.accent : Cores.primary;
    return Tocavel(
      onTap: onTap,
      semanticLabel: 'Ver o próximo nível',
      child: Caixa3D(
        radius: 18,
        color: Cores.surface,
        borderColor: Cores.surfaceContainerHigh,
        baseColor: Cores.surfaceContainerHigh,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 14,
          children: [
            _FormaBloqueada(diamond: next == NivelTrilha.dificil),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    'A SEGUIR\u2002\u2002NÍVEL ${next.number}'
                    '\u2002\u2002${next.label.toUpperCase()}',
                    style: TextStyle(
                      fontFamily: Tipografia.family,
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.32,
                      color: color,
                    ),
                  ),
                  Text(
                    _message,
                    style: Tipografia.body.copyWith(
                      fontSize: 14,
                      height: 1.35,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icone(
              Icones.chevronRight,
              size: 18,
              color: Cores.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Cadeado de 44 dp num quadrado (Médio) ou num losango (Difícil).
class _FormaBloqueada extends StatelessWidget {
  const _FormaBloqueada({required this.diamond});

  final bool diamond;

  @override
  Widget build(BuildContext context) {
    const lock = Icone(
      Icones.lock,
      size: 18,
      strokeWidth: 2.2,
      color: Cores.outline,
    );
    final box = Caixa3D(
      width: 44,
      height: 44,
      radius: diamond ? 9 : Raios.l,
      color: Cores.surfaceContainerHigh,
      baseColor: Cores.outlineVariant,
      child: Center(
        child: diamond
            ? Transform.rotate(angle: -math.pi / 4, child: lock)
            : lock,
      ),
    );
    if (!diamond) return box;
    // `rotate(45deg) scale(.82)`: cabe no mesmo espaço de 44 dp.
    return Transform.rotate(
      angle: math.pi / 4,
      child: Transform.scale(scale: 0.82, child: box),
    );
  }
}
