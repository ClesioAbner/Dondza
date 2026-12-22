import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/widgets/no_trilha.dart';
import 'package:dondza/features/trail/domain/janela_trilha.dart';
import 'package:dondza/features/trail/domain/unidade_trilha.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const iniciante = UnidadeTrilha(
    level: NivelTrilha.iniciante,
    number: 1,
    title: 'O nosso país',
    lessons: 6,
    finalTest: false,
  );
  const medio = UnidadeTrilha(
    level: NivelTrilha.medio,
    number: 3,
    title: 'Moçambique de norte a sul',
    lessons: 6,
    finalTest: true,
  );

  group('PosicaoTrilha.advance', () {
    test('avança um passo dentro do nível', () {
      expect(
        const PosicaoTrilha(step: 1).advance(iniciante.steps),
        const PosicaoTrilha(step: 2),
      );
    });

    test('depois da última lição do Iniciante abre o Médio', () {
      expect(
        const PosicaoTrilha(step: 5).advance(iniciante.steps),
        const PosicaoTrilha(level: NivelTrilha.medio),
      );
    });

    test('o teste final do Médio abre o Difícil', () {
      const finalTest = PosicaoTrilha(level: NivelTrilha.medio, step: 6);
      expect(
        finalTest.advance(medio.steps),
        const PosicaoTrilha(level: NivelTrilha.dificil),
      );
    });

    test('no fim do Difícil fica no teste final', () {
      const end = PosicaoTrilha(level: NivelTrilha.dificil, step: 6);
      expect(end.advance(7), end);
    });
  });

  group('trailWindow', () {
    List<(int, EstadoNo)?> describe(List<LugarTrilha?> slots) => [
      for (final slot in slots) slot == null ? null : (slot.step, slot.state),
    ];

    test('T02: feito, atual, bloqueado', () {
      expect(describe(trailWindow(iniciante, 1)), [
        (0, EstadoNo.done),
        (1, EstadoNo.current),
        (2, EstadoNo.locked),
      ]);
    });

    test('T01: o troféu aparece no fim', () {
      expect(describe(trailWindow(medio, 2)), [
        (1, EstadoNo.done),
        (2, EstadoNo.current),
        (3, EstadoNo.locked),
        (6, EstadoNo.trophy),
      ]);
    });

    test('na primeira lição não há nó anterior', () {
      expect(trailWindow(medio, 0).first, isNull);
    });

    test('o troféu pode ser o nó atual', () {
      final slots = trailWindow(medio, 6);
      expect(slots[1]?.state, EstadoNo.trophy);
      expect(slots[1]?.isCurrent, isTrue);
      expect(slots[2], isNull);
    });
  });
}
