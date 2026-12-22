import 'package:dondza/core/progress/trail_position.dart';
import 'package:dondza/core/trail_level.dart';
import 'package:dondza/core/widgets/trail_node.dart';
import 'package:dondza/features/trail/domain/trail_unit.dart';
import 'package:dondza/features/trail/domain/trail_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const iniciante = TrailUnit(
    level: TrailLevel.iniciante,
    number: 1,
    title: 'O nosso país',
    lessons: 6,
    finalTest: false,
  );
  const medio = TrailUnit(
    level: TrailLevel.medio,
    number: 3,
    title: 'Moçambique de norte a sul',
    lessons: 6,
    finalTest: true,
  );

  group('TrailPosition.advance', () {
    test('avança um passo dentro do nível', () {
      expect(
        const TrailPosition(step: 1).advance(iniciante.steps),
        const TrailPosition(step: 2),
      );
    });

    test('depois da última lição do Iniciante abre o Médio', () {
      expect(
        const TrailPosition(step: 5).advance(iniciante.steps),
        const TrailPosition(level: TrailLevel.medio),
      );
    });

    test('o teste final do Médio abre o Difícil', () {
      const finalTest = TrailPosition(level: TrailLevel.medio, step: 6);
      expect(
        finalTest.advance(medio.steps),
        const TrailPosition(level: TrailLevel.dificil),
      );
    });

    test('no fim do Difícil fica no teste final', () {
      const end = TrailPosition(level: TrailLevel.dificil, step: 6);
      expect(end.advance(7), end);
    });
  });

  group('trailWindow', () {
    List<(int, TrailNodeState)?> describe(List<TrailSlot?> slots) => [
      for (final slot in slots) slot == null ? null : (slot.step, slot.state),
    ];

    test('T02: feito, atual, bloqueado', () {
      expect(describe(trailWindow(iniciante, 1)), [
        (0, TrailNodeState.done),
        (1, TrailNodeState.current),
        (2, TrailNodeState.locked),
      ]);
    });

    test('T01: o troféu aparece no fim', () {
      expect(describe(trailWindow(medio, 2)), [
        (1, TrailNodeState.done),
        (2, TrailNodeState.current),
        (3, TrailNodeState.locked),
        (6, TrailNodeState.trophy),
      ]);
    });

    test('na primeira lição não há nó anterior', () {
      expect(trailWindow(medio, 0).first, isNull);
    });

    test('o troféu pode ser o nó atual', () {
      final slots = trailWindow(medio, 6);
      expect(slots[1]?.state, TrailNodeState.trophy);
      expect(slots[1]?.isCurrent, isTrue);
      expect(slots[2], isNull);
    });
  });
}
