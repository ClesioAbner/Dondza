import 'package:dondza/core/progress/controlador_progresso.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/repositorio_progresso.dart';
import 'package:dondza/features/challenges/controlador_desafios.dart';
import 'package:dondza/features/challenges/controlador_partida.dart';
import 'package:dondza/features/challenges/domain/batalha.dart';
import 'package:dondza/features/challenges/domain/partida.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/desafios_teste.dart';

void main() {
  final data = dadosDesafios();
  final beto = data.person('beto');
  Partida start([String category = 'cultura']) =>
      Partida.start(data, opponent: beto, category: category);

  group('Dados', () {
    test('lê pessoas, batalhas e perguntas do JSON', () {
      expect(data.people, hasLength(6));
      expect(data.battles, hasLength(4));
      expect(data.questions['cultura'], hasLength(data.rounds));
      expect(data.questions['matematica'], hasLength(data.rounds));
      expect(beto.withArticle, 'o Beto');
      expect(data.person('catia').initial, 'C');
    });

    test('as batalhas da lista estão na fase e no placar do design', () {
      final b1 = data.battle('b1')!;
      expect(b1.phase, FaseBatalha.tuaVez);
      expect((b1.myScore, b1.theirScore, b1.round), (3, 2, 4));
      final b2 = data.battle('b2')!;
      expect((b2.myScore, b2.theirScore, b2.round), (1, 4, 5));
      expect(data.battle('b3')!.phase, FaseBatalha.espera);
      final b4 = data.battle('b4')!;
      expect(b4.phase, FaseBatalha.terminada);
      expect((b4.won, b4.myScore, b4.theirScore), (true, 5, 3));
    });

    test('a turma soma os pontos de quem ajudou', () {
      expect(data.classBattle.myPoints, 1240);
    });
  });

  group('Partida', () {
    test('ganha 5–3 contra o padrão do Beto', () {
      final match = jogar(start(), [
        true,
        true,
        false,
        true,
        false,
        true,
        true,
      ]);
      expect(match.finished, isTrue);
      expect((match.myScore, match.theirScore), (5, 3));
      expect((match.won, match.mistakes, match.xp), (true, 2, 60));
    });

    test('o adversário escolhe a certa ou a primeira errada', () {
      final match = start();
      final q = match.questions[1];
      expect(match.theirs[1], isFalse);
      expect(match.theirChoice(1), isNot(q.correct));
      expect(match.theirChoice(0), match.questions[0].correct);
    });

    test('saltar não conta para nenhum dos dois e gasta a ajuda', () {
      final match = start().skip();
      expect(match.played, 1);
      expect((match.myScore, match.theirScore), (0, 0));
      expect(match.powerUps.skip, data.powerUps.skip - 1);
    });

    test('50:50 tira duas erradas e +10 s dá mais tempo', () {
      final half = start().fiftyFifty();
      expect(half.removed, hasLength(2));
      expect(half.removed, isNot(contains(half.question.correct)));
      expect(half.powerUps.fiftyFifty, data.powerUps.fiftyFifty - 1);
      final more = start().moreTime();
      expect(more.roundSeconds, data.secondsPerRound + 10);
      // Na ronda seguinte volta ao normal.
      expect(jogar(more, [true]).roundSeconds, data.secondsPerRound);
    });

    test('tempo esgotado conta como errada', () {
      final match = start().answer(null, 15);
      expect(match.mine.single, isFalse);
      expect(match.myChoices.single, isNull);
    });

    test('continuar uma batalha da lista começa na ronda dela', () {
      final b1 = data.battle('b1')!;
      final match = Partida.start(
        data,
        opponent: beto,
        category: b1.category,
        battle: b1,
      );
      expect(match.played, 3);
      expect(match.theirs.take(4), [true, false, true, false]);
      expect((match.myScore, match.theirScore), (3, 2));
    });

    test('um tema sem perguntas usa o primeiro que tem', () {
      expect(start('fisica').category, data.questions.keys.first);
    });
  });

  group('Registo', () {
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          ...desafios(),
          repositorioProgressoProvider.overrideWithValue(
            RepositorioProgressoMemoria(const ProgressoConvidado()),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('vitória, derrota e empate', () async {
      final c = container();
      await c.read(desafiosProvider.future);
      final notifier = c.read(desafiosProvider.notifier);
      notifier.recordResult(won: true);
      expect(c.read(desafiosProvider).value!.wins, data.wins + 1);
      expect(c.read(desafiosProvider).value!.streak, data.streak + 1);
      notifier.recordResult(won: false, tie: true);
      expect(c.read(desafiosProvider).value!.streak, data.streak + 1);
      notifier.recordResult(won: false);
      expect(c.read(desafiosProvider).value!.losses, data.losses + 1);
      expect(c.read(desafiosProvider).value!.streak, 0);
    });

    test('o resultado guarda-se uma só vez e termina a batalha', () async {
      final c = container();
      await c.read(desafiosProvider.future);
      await c.read(partidaProvider.notifier).resume(data.battle('b1')!);
      for (var i = 0; i < 4; i++) {
        final q = c.read(partidaProvider)!.question;
        c.read(partidaProvider.notifier).answer(q.correct, 5);
      }
      final xp = c.read(progressoProvider).xp;
      await c.read(partidaProvider.notifier).record();
      await c.read(partidaProvider.notifier).record();
      expect(c.read(progressoProvider).xp, xp + 60);
      final after = c.read(desafiosProvider).value!;
      expect(after.wins, data.wins + 1);
      expect(after.battle('b1')!.phase, FaseBatalha.terminada);
    });
  });
}
