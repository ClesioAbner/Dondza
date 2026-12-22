import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:dondza/features/trail/t04_trilha_nova_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Capturas do caminho único para entrar: A05 → A07 → A08 e, numa conta
/// nova, A04 → A09 → H38 → T04. Os formulários são preenchidos a sério.
void main() {
  setUpAll(loadAppFonts);

  /// Já jogou uma lição: 40 XP e 1 dia de sequência.
  final afterFirstLesson = ProgressoConvidado(
    xp: 40,
    firstLessonDone: true,
    trail: const PosicaoTrilha(step: 1),
    streak: Sequencia(days: 1, lastDay: testNow, playedDays: [testNow]),
  );

  /// Como no design: o teclado do sistema (268 dp) está aberto.
  void openKeyboard(WidgetTester tester) {
    tester.view.viewInsets = const FakeViewPadding(bottom: 268 * 2);
  }

  void closeKeyboard(WidgetTester tester) {
    tester.view.viewInsets = FakeViewPadding.zero;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settleImages(tester);
  }

  /// Escreve [text] no campo editável número [index] do ecrã.
  Future<void> type(WidgetTester tester, String text, {int index = 0}) async {
    final field = find.byType(EditableText).at(index);
    await tester.tap(field);
    await tester.enterText(field, text);
    // As caixas mudam de cor com uma transição curta, que começa no
    // primeiro frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('A05 Entrar', (tester) async {
    await pumpDondza(tester, Rotas.entrar, overrides: sessao(profile: null));
    await settleImages(tester);
    await expectScreen('A05_Entrar');
  });

  testWidgets('Entrar com o número: A07 → A08', (tester) async {
    await pumpDondza(
      tester,
      Rotas.entrarNumero,
      overrides: sessao(profile: null),
    );
    openKeyboard(tester);
    await settleImages(tester);
    await type(tester, '841234567');
    await expectScreen('A07_EntrarNumero');

    await tapText(tester, 'Receber código');
    await type(tester, '4829');
    await expectScreen('A08_CodigoEntrar');
  });

  testWidgets('Conta nova: A08 → A04 → A09 → H38 → T04', (tester) async {
    await pumpDondza(
      tester,
      Rotas.entrarNumero,
      overrides: sessao(profile: null, progress: afterFirstLesson),
    );
    openKeyboard(tester);
    await settleImages(tester);
    await type(tester, '821112233');
    await tapText(tester, 'Receber código');
    await type(tester, '851234');
    await tapText(tester, 'Entrar');

    await type(tester, 'Ana Macuácua');
    await expectScreen('A04_Nome');

    closeKeyboard(tester);
    await tapText(tester, 'Continuar');
    await expectScreen('A09_Meta');

    await tapText(tester, 'Continuar');
    await expectScreen('H38_ContaCriada');

    await tapText(tester, 'Continuar a trilha');
    expect(find.byType(EcraTrilhaNova), findsOneWidget);
    await expectScreen('T04_TrilhaNova');
  });
}
