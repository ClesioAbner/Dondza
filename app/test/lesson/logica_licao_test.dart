import 'package:dondza/core/progress/controlador_progresso.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/vidas.dart';
import 'package:dondza/features/challenges/domain/partida.dart';
import 'package:dondza/features/challenges/domain/revisao_partida.dart';
import 'package:dondza/features/lesson/controlador_licao.dart';
import 'package:dondza/features/lesson/data/repositorio_licoes.dart';
import 'package:dondza/features/lesson/domain/licao.dart';
import 'package:dondza/features/lesson/domain/pergunta.dart';
import 'package:dondza/features/lesson/domain/sessao_licao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/convidado.dart';
import '../support/desafios_teste.dart';

/// Duas perguntas de escolha múltipla; a certa é sempre a opção 1.
const _licao = Licao(
  id: 'teste',
  title: 'Teste',
  questions: [
    Pergunta(
      type: TipoPergunta.multipleChoice,
      topic: 'GEOGRAFIA',
      prompt: 'Capital de Moçambique?',
      options: ['Beira', 'Maputo', 'Nampula'],
      answer: 1,
      explanation: 'Maputo é a capital.',
      wrongExplanations: {0: 'A Beira fica em Sofala.'},
    ),
    Pergunta(
      type: TipoPergunta.multipleChoice,
      topic: 'GEOGRAFIA',
      prompt: 'Maior rio?',
      options: ['Limpopo', 'Zambeze', 'Save'],
      answer: 1,
      explanation: 'O Zambeze é o maior.',
    ),
  ],
);

const _contexto = ContextoLicao(unitTitle: 'Unidade', number: 1, count: 3);

class _Licoes implements RepositorioLicoes {
  const _Licoes();

  @override
  Future<Licao> nextLesson(String categoryId) async => _licao;
}

void main() {
  ProviderContainer container({
    ProgressoConvidado progress = const ProgressoConvidado(),
  }) {
    final c = ProviderContainer(
      overrides: [
        ...guest(progress: progress),
        repositorioLicoesProvider.overrideWithValue(const _Licoes()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  ControladorLicao lesson(ProviderContainer c) =>
      c.read(controladorLicaoProvider.notifier);

  group('Lição', () {
    test('certa dá XP; errada custa uma vida', () async {
      final c = container();
      await lesson(c).start(_contexto);

      lesson(c)
        ..select(1)
        ..check();
      expect(c.read(controladorLicaoProvider)!.phase, FaseResposta.correct);
      expect(c.read(progressoProvider).xp, ControladorLicao.xpPerAnswer);

      expect(lesson(c).next(), PassoLicao.nextQuestion);
      lesson(c)
        ..select(0)
        ..check();
      expect(c.read(controladorLicaoProvider)!.phase, FaseResposta.wrong);
      expect(c.read(progressoProvider).lives.count, Vidas.max - 1);

      expect(lesson(c).next(), PassoLicao.finished);
      final result = c.read(controladorLicaoProvider)!.result!;
      expect((result.xp, result.accuracy), (10, 50));
    });

    test('a praticar (X03) os erros não custam vidas', () async {
      final c = container();
      await lesson(c).start(_contexto.asPractice());
      lesson(c)
        ..select(0)
        ..check();
      expect(c.read(progressoProvider).lives.count, Vidas.max);
    });

    test('a explicação é a da opção errada escolhida', () {
      final q = _licao.questions.first;
      expect(q.explanationFor(0), 'A Beira fica em Sofala.');
      expect(q.explanationFor(2), q.explanation);
      expect(q.explanationFor(null), q.explanation);
    });
  });

  group('Revisão da batalha (K05 «Rever»)', () {
    test('cada erro abre já respondido e no fim volta', () {
      final c = container(
        progress: const ProgressoConvidado(lives: Vidas(count: 0)),
      );
      lesson(c).review(_licao, [0, null]);

      var session = c.read(controladorLicaoProvider)!;
      expect(session.isReview, isTrue);
      expect((session.phase, session.selected), (FaseResposta.wrong, 0));

      // Sem vidas, a revisão continua: não é uma lição.
      expect(lesson(c).next(), PassoLicao.nextQuestion);
      session = c.read(controladorLicaoProvider)!;
      expect((session.index, session.phase), (1, FaseResposta.wrong));
      expect(session.selected, isNull);

      expect(lesson(c).next(), PassoLicao.reviewed);
      expect(c.read(controladorLicaoProvider), isNull);
      expect(c.read(progressoProvider).xp, 0);
    });

    test('a batalha passa as rondas erradas e as escolhas', () {
      final data = dadosDesafios();
      final match = jogar(
        Partida.start(data, opponent: data.person('beto'), category: 'cultura'),
        [true, false, true, true, false, true, true],
      );
      expect(match.wrongRounds, [1, 4]);
      final review = match.reviewLesson('CULTURA');
      expect(review.questions, hasLength(2));
      expect(review.questions.first.prompt, match.questions[1].text);
      expect(review.questions.first.topic, 'CULTURA');
      expect(match.reviewChoices, [match.myChoices[1], match.myChoices[4]]);
    });
  });
}
