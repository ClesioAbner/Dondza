import 'package:flutter/foundation.dart';

import '../../../core/widgets/no_trilha.dart';
import 'unidade_trilha.dart';

/// Um nó visível da trilha: o passo e o estado.
@immutable
class LugarTrilha {
  const LugarTrilha(this.step, this.state, {this.isCurrent = false});

  final int step;
  final EstadoNo state;

  /// É o nó atual (o troféu também pode ser).
  final bool isCurrent;
}

/// Os nós que a trilha mostra à volta do passo [step], como nos designs:
/// o anterior (feito), o atual, o seguinte (bloqueado) e, se houver teste
/// final ainda por mostrar, o troféu no fim. `null` = posição vazia.
List<LugarTrilha?> trailWindow(UnidadeTrilha unit, int step) {
  LugarTrilha? at(int s) {
    if (s < 0 || s >= unit.steps) return null;
    final trophy = unit.isFinalTest(s);
    if (s < step) return LugarTrilha(s, EstadoNo.done);
    if (s == step) {
      return LugarTrilha(
        s,
        trophy ? EstadoNo.trophy : EstadoNo.current,
        isCurrent: true,
      );
    }
    return LugarTrilha(s, trophy ? EstadoNo.trophy : EstadoNo.locked);
  }

  return [
    at(step - 1),
    at(step),
    at(step + 1),
    // O troféu fica sempre no fim, mesmo que ainda faltem lições.
    if (unit.finalTest && step + 1 < unit.lessons) at(unit.lessons),
  ];
}
