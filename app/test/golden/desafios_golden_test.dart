import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:dondza/features/challenges/data/repositorio_desafios.dart';
import 'package:dondza/features/challenges/domain/partida.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';
import '../support/desafios_teste.dart';

/// Capturas dos Desafios (J01, K01–K08, F27, H39), para comparar com
/// `dondza-design/screenshots/`. A Ana do design: nível 7 (3320 XP),
/// 7 dias seguidos; a batalha é contra o Beto.
void main() {
  setUpAll(loadAppFonts);

  final data = dadosDesafios();
  final beto = data.person('beto');
  Partida start(String category) =>
      Partida.start(data, opponent: beto, category: category);

  // Na última ronda de Cultura, a ganhar 4–3 (o Beto erra a última).
  final lastRound = jogar(start('cultura'), [
    true,
    true,
    false,
    true,
    false,
    true,
  ]);
  final finished = jogar(lastRound, [true], seconds: 4);

  Future<void> open(
    WidgetTester tester,
    String route, {
    String category = 'cultura',
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      route,
      overrides: [
        ...guest(
          progress: ProgressoConvidado(
            xp: 3320,
            firstLessonDone: true,
            categoryId: category,
            streak: Sequencia(days: 7, best: 7, lastDay: testNow),
          ),
          profile: RepositorioContaFalso.sample,
        ),
        ...extra,
      ],
    );
    await settleImages(tester);
  }

  testWidgets('J01 Jogar', (tester) async {
    await open(tester, Rotas.desafios, extra: desafios());
    await expectScreen('J01_Jogar');
  });

  testWidgets('K01 Batalhas', (tester) async {
    await open(tester, Rotas.batalhas, extra: desafios());
    await expectScreen('K01_Batalhas');
  });

  testWidgets('K02 Procurar', (tester) async {
    await open(
      tester,
      Rotas.procurar,
      category: 'matematica',
      extra: desafios(),
    );
    await expectScreen('K02_Procurar');
  });

  testWidgets('K03 VS', (tester) async {
    await open(
      tester,
      Rotas.versus,
      extra: desafios(match: start('matematica')),
    );
    await expectScreen('K03_VS');
  });

  testWidgets('K04 Pergunta da batalha', (tester) async {
    await open(
      tester,
      Rotas.batalhaPergunta,
      extra: desafios(match: lastRound),
    );
    await expectScreen('K04_BatalhaPergunta');
  });

  testWidgets('K08 Ronda', (tester) async {
    await open(tester, Rotas.ronda, extra: desafios(match: finished));
    await expectScreen('K08_Ronda');
  });

  testWidgets('K05 Resultado', (tester) async {
    // Com 2 seguidas antes, a vitória faz as 3 do design.
    await open(
      tester,
      Rotas.batalhaResultado,
      extra: desafios(data: data.copyWith(streak: 2), match: finished),
    );
    await expectScreen('K05_BatalhaResultado');
  });

  testWidgets('K06 Turmas', (tester) async {
    await open(tester, Rotas.turmas, extra: desafios());
    await expectScreen('K06_Turmas');
  });

  testWidgets('K07 Amigos', (tester) async {
    await open(tester, Rotas.amigos, extra: desafios());
    await expectScreen('K07_Amigos');
  });

  testWidgets('F27 Sem ligação', (tester) async {
    await open(
      tester,
      Rotas.semLigacao,
      extra: [...desafios(), ligadoProvider.overrideWithValue(false)],
    );
    await expectScreen('F27_SemLigacao');
  });

  testWidgets('H39 Notificações', (tester) async {
    await open(tester, Rotas.avisos, extra: desafios());
    await expectScreen('H39_Avisos');
  });
}
