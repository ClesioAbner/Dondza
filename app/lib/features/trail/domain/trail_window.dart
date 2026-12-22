import 'package:flutter/foundation.dart';

import '../../../core/widgets/trail_node.dart';
import 'trail_unit.dart';

/// Um nó visível da trilha: o passo e o estado.
@immutable
class TrailSlot {
  const TrailSlot(this.step, this.state, {this.isCurrent = false});

  final int step;
  final TrailNodeState state;

  /// É o nó atual (o troféu também pode ser).
  final bool isCurrent;
}

/// Os nós que a trilha mostra à volta do passo [step], como nos designs:
/// o anterior (feito), o atual, o seguinte (bloqueado) e, se houver teste
/// final ainda por mostrar, o troféu no fim. `null` = posição vazia.
List<TrailSlot?> trailWindow(TrailUnit unit, int step) {
  TrailSlot? at(int s) {
    if (s < 0 || s >= unit.steps) return null;
    final trophy = unit.isFinalTest(s);
    if (s < step) return TrailSlot(s, TrailNodeState.done);
    if (s == step) {
      return TrailSlot(
        s,
        trophy ? TrailNodeState.trophy : TrailNodeState.current,
        isCurrent: true,
      );
    }
    return TrailSlot(s, trophy ? TrailNodeState.trophy : TrailNodeState.locked);
  }

  return [
    at(step - 1),
    at(step),
    at(step + 1),
    // O troféu fica sempre no fim, mesmo que ainda faltem lições.
    if (unit.finalTest && step + 1 < unit.lessons) at(unit.lessons),
  ];
}
