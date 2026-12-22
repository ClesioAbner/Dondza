import 'package:dondza/app/routes.dart';
import 'package:dondza/core/clock.dart';
import 'package:dondza/core/progress/guest_progress.dart';
import 'package:dondza/core/progress/streak.dart';
import 'package:dondza/core/progress/trail_position.dart';
import 'package:dondza/core/trail_level.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/guest.dart';
import '../support/screenshot.dart';

/// O nó atual abre a lição e, ao acabar, a trilha avança um nó.
void main() {
  setUpAll(loadAppFonts);

  // Já jogou hoje e já viu o convite: o B13 volta direto à trilha.
  final playedToday = GuestProgress(
    xp: 40,
    firstLessonDone: true,
    savePromptSeen: true,
    streak: Streak(
      days: 1,
      best: 1,
      lastDay: testNow,
      playedDays: [dayOf(testNow)],
    ),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder.last);
    await settleImages(tester);
  }

  /// Responde certo às 5 perguntas da lição de exemplo.
  Future<void> playLesson(WidgetTester tester) async {
    for (final answer in [
      'Zambeze',
      'Verdadeiro',
      '1975',
      'Verdadeiro',
      'cidadãos',
    ]) {
      await tap(tester, find.text(answer));
      await tap(tester, find.text('Verificar'));
      await tap(tester, find.text('Continuar'));
    }
  }

  testWidgets('T02: acabar a lição 2 avança para a lição 3', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDondza(
      tester,
      AppRoutes.trilha,
      overrides: guest(
        progress: playedToday.copyWith(trail: const TrailPosition(step: 1)),
      ),
    );
    await settleImages(tester);
    expect(find.bySemanticsLabel('Lição 1, feita'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Lição atual, começar'));
    await settleImages(tester);
    await playLesson(tester);
    expect(find.text('O nosso país, lição 2 de 6.'), findsOneWidget);

    await tap(tester, find.text('Continuar'));
    expect(find.bySemanticsLabel('Lição 2, feita'), findsOneWidget);
    expect(find.bySemanticsLabel('Lição 4, bloqueada'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('T01: o teste final do Médio abre o X02 e o Difícil', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpDondza(
      tester,
      AppRoutes.trilha,
      overrides: guest(
        progress: playedToday.copyWith(
          trail: const TrailPosition(level: TrailLevel.medio, step: 6),
        ),
      ),
    );
    await settleImages(tester);

    await tap(
      tester,
      find.bySemanticsLabel('Teste final do nível Médio, começar'),
    );
    await settleImages(tester);
    await playLesson(tester);
    await tap(tester, find.text('Continuar'));

    expect(find.text('Agora és Difícil!'), findsOneWidget);
    expect(
      find.text(
        'Terminaste o Médio com 100% certas. O caminho muda a partir daqui.',
      ),
      findsOneWidget,
    );

    await tap(tester, find.bySemanticsLabel('Fechar'));
    expect(find.text('Grandes nomes da história'), findsOneWidget);
    semantics.dispose();
  });
}
