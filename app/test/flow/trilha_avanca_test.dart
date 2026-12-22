import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:dondza/core/progress/vidas.dart';
import 'package:dondza/core/relogio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

/// O nó atual abre a lição e, ao acabar, a trilha avança um nó.
void main() {
  setUpAll(loadAppFonts);

  // Já jogou hoje e já viu o convite: o B13 volta direto à trilha.
  final playedToday = ProgressoConvidado(
    xp: 40,
    firstLessonDone: true,
    savePromptSeen: true,
    streak: Sequencia(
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
      Rotas.trilha,
      overrides: guest(
        progress: playedToday.copyWith(trail: const PosicaoTrilha(step: 1)),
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
      Rotas.trilha,
      overrides: guest(
        progress: playedToday.copyWith(
          trail: const PosicaoTrilha(level: NivelTrilha.medio, step: 6),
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

  testWidgets('com a última vida, um erro abre o X03', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDondza(
      tester,
      Rotas.trilha,
      overrides: guest(
        progress: playedToday.copyWith(lives: const Vidas(count: 1)),
      ),
    );
    await settleImages(tester);
    await tap(tester, find.bySemanticsLabel('Lição atual, começar'));
    await tap(tester, find.text('Limpopo'));
    await tap(tester, find.text('Verificar'));
    await tap(tester, find.text('Continuar'));
    expect(find.text('Ficaste sem vidas'), findsOneWidget);
    semantics.dispose();
  });
}
