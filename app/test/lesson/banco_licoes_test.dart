import 'package:dondza/core/catalog/repositorio_temas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/lesson/data/banco_perguntas.dart';
import 'package:dondza/features/lesson/data/repositorio_licoes.dart';
import 'package:dondza/features/lesson/domain/licao.dart';
import 'package:dondza/features/lesson/domain/pergunta.dart';
import 'package:flutter_test/flutter_test.dart';

/// O sítio da trilha: lição [number] de 6 do [level].
ContextoLicao _at(NivelTrilha level, int number, {bool finalTest = false}) =>
    ContextoLicao(
      unitTitle: 'Teste final',
      number: number,
      count: 6,
      level: level,
      finalTest: finalTest,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repository = RepositorioLicoesBanco(const RepositorioTemasFalso());

  test('a lição n da trilha é a lição n do nível, e depois repete', () async {
    Future<String> idAt(int number) async => (await repository.nextLesson(
      'matematica',
      _at(NivelTrilha.medio, number),
    )).id;

    expect(await idAt(1), 'mat-med-l1');
    expect(await idAt(2), 'mat-med-l2');
    expect(await idAt(3), 'mat-med-l1');
  });

  test('cada tipo do banco vira o formato certo do ecrã', () async {
    final lesson = await repository.nextLesson(
      'matematica',
      _at(NivelTrilha.dificil, 1),
    );
    final [multiple, trueFalse, _, fillBlank, _] = lesson.questions;

    expect(multiple.type, TipoPergunta.multipleChoice);
    expect(multiple.topic, 'EXPONENCIAIS E LOGARITMOS');
    expect(multiple.correctOption, '3');

    // «2⁵ é igual a 25» é falso: a resposta certa é «Falso» (índice 1).
    expect(trueFalse.type, TipoPergunta.trueFalse);
    expect(trueFalse.topic, BancoPerguntas.trueFalseTopic);
    expect(trueFalse.correctOption, 'Falso');

    expect(fillBlank.type, TipoPergunta.fillBlank);
    expect(fillBlank.prompt, BancoPerguntas.fillBlankPrompt);
    expect(fillBlank.sentence, contains(Pergunta.blank));
    expect(fillBlank.correctOption, '+');
  });

  test('o teste final junta perguntas de todas as lições do nível', () async {
    final test = await repository.nextLesson(
      'fisica',
      _at(NivelTrilha.iniciante, 7, finalTest: true),
    );

    expect(test.questions, hasLength(5));
    expect(
      test.questions.map((q) => q.type),
      // A mesma mistura de uma lição: 3 + 1 + 1.
      containsAllInOrder([
        TipoPergunta.multipleChoice,
        TipoPergunta.trueFalse,
        TipoPergunta.multipleChoice,
        TipoPergunta.fillBlank,
        TipoPergunta.multipleChoice,
      ]),
    );
    expect(test.questions.first.topic, 'GRANDEZAS E UNIDADES SI');
    expect(test.questions[1].topic, BancoPerguntas.trueFalseTopic);
    expect(test.questions[2].topic, 'GRANDEZAS E UNIDADES SI');
  });

  test('um tema sem perguntas no banco usa a lição de exemplo', () async {
    final lesson = await repository.nextLesson(
      'cultura',
      _at(NivelTrilha.iniciante, 1),
    );

    expect(lesson.id, 'demo');
  });

  test('todas as lições do banco abrem nos ecrãs', () async {
    final catalog = await const RepositorioTemasFalso().load();

    for (final discipline in catalog.disciplines) {
      for (final level in NivelTrilha.values) {
        for (final number in [1, 2]) {
          final lesson = await repository.nextLesson(
            discipline.id,
            _at(level, number),
          );
          expect(lesson.questions, hasLength(5), reason: lesson.id);
          for (final q in lesson.questions) {
            expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          }
        }
      }
    }
  });

  test('as disciplinas sem ícone no design mostram o globo', () async {
    final catalog = await const RepositorioTemasFalso().load();

    expect(catalog.disciplineFor('fisica')!.icon, 'assets/img/ic_fisica.png');
    expect(catalog.disciplineFor('ingles')!.icon, 'assets/img/ic_cultura.png');
    expect(catalog.disciplineFor('cultura'), isNull);
    // As batalhas continuam a encontrar os seus temas.
    expect(catalog.byId('cultura').name, 'Cultura geral');
  });
}
