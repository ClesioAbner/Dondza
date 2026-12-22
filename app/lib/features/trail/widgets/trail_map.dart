import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/dondo.dart';
import '../../../core/trail_level.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/trail_window.dart';
import '../trail_geometry.dart';
import 'start_label.dart';
import 'trail_path.dart';

/// O mapa da trilha: o caminho tracejado, os nós, a etiqueta «COMEÇAR»
/// por cima do nó atual e o Dondo. Usa as coordenadas dos HTML.
class TrailMap extends StatelessWidget {
  const TrailMap({
    super.key,
    required this.level,
    required this.slots,
    required this.onStart,
  });

  final TrailLevel level;

  /// Nós visíveis (ver `trailWindow`); `null` = posição vazia.
  final List<TrailSlot?> slots;

  /// Toque no nó atual.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final geometry = TrailGeometry.of(level);
    final current = slots.indexWhere((slot) => slot?.isCurrent ?? false);
    // Tudo sobe 8 dp: o conteúdo do HTML começa acima do fim da barra.
    Offset place(Offset html) => html.translate(0, -TrailGeometry.htmlTop);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: TrailPath(
            points: [for (final p in geometry.pathPoints) place(p)],
            color: geometry.pathColor,
          ),
        ),
        for (var i = 0; i < slots.length && i < geometry.nodes.length; i++)
          if (slots[i] case final slot?)
            _NodeAt(
              center: place(geometry.nodes[i]),
              child: TrailNode(
                level: level,
                state: slot.state,
                isCurrent: slot.isCurrent,
                onTap: slot.isCurrent ? onStart : null,
                semanticLabel: _label(slot),
              ),
            ),
        if (current >= 0) _startLabel(place(geometry.nodes[current])),
        Positioned(
          left: geometry.mascotAt.dx,
          top: place(geometry.mascotAt).dy,
          child: Dondo(geometry.mascot, size: geometry.mascotSize),
        ),
      ],
    );
  }

  /// A etiqueta fica 50 dp acima do topo do nó atual, centrada nele.
  Widget _startLabel(Offset center) {
    final node = TrailNode(level: level, state: TrailNodeState.current);
    return Positioned(
      left: center.dx - 62,
      width: 124,
      top: center.dy - node.size / 2 - 50,
      child: Center(
        child: StartLabel(
          color: level == TrailLevel.dificil
              ? DzColors.accent
              : DzColors.primary,
        ),
      ),
    );
  }

  /// O que o leitor de ecrã diz de cada nó (`aria-label` dos HTML).
  String _label(TrailSlot slot) {
    final finalTest = slot.state == TrailNodeState.trophy;
    if (finalTest) {
      final name = 'Teste final do nível ${level.label}';
      return slot.isCurrent ? '$name, começar' : '$name, bloqueado';
    }
    final lesson = 'Lição ${slot.step + 1}';
    return switch (slot.state) {
      TrailNodeState.done => '$lesson, feita',
      TrailNodeState.locked => '$lesson, bloqueada',
      _ => 'Lição atual, começar',
    };
  }
}

/// Um nó centrado em [center].
class _NodeAt extends StatelessWidget {
  const _NodeAt({required this.center, required this.child});

  final Offset center;
  final TrailNode child;

  @override
  Widget build(BuildContext context) {
    final half = child.extent / 2;
    return Positioned(
      left: center.dx - half,
      top: center.dy - half,
      child: child,
    );
  }
}
