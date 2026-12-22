import 'package:dondza/app/routes.dart';
import 'package:dondza/core/progress/guest_progress.dart';
import 'package:dondza/core/progress/lives.dart';
import 'package:dondza/core/progress/streak.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/guest.dart';
import '../support/screenshot.dart';

/// Capturas do fluxo «Primeira vez, sem conta» e da lição, para comparar
/// com `dondza-design/screenshots/`. O fluxo é jogado com toques reais.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settleImages(tester);
  }

  testWidgets('A06 Entrada', (tester) async {
    await pumpDondza(tester, AppRoutes.entrada, overrides: guest());
    await settleImages(tester);
    await expectScreen('A06_Entrada');
  });

  testWidgets('J02 Categoria', (tester) async {
    await pumpDondza(tester, AppRoutes.categorias, overrides: guest());
    await settleImages(tester);
    await expectScreen('J02_Categorias');
  });

  testWidgets('Lição completa: B10 → B11 → B14 → B12 → B15 → B13 → H42', (
    tester,
  ) async {
    await pumpDondza(tester, AppRoutes.categorias, overrides: guest());
    await settleImages(tester);
    await tapText(tester, 'Começar com Cultura geral');
    // A lição carrega de um ficheiro: dá-lhe mais uma volta.
    await settleImages(tester);

    // 1 · escolha múltipla, certa.
    await tapText(tester, 'Zambeze');
    await expectScreen('B10_Pergunta');
    await tapText(tester, 'Verificar');
    await expectScreen('B11_Certo');
    await tapText(tester, 'Continuar');

    // 2 · verdadeiro ou falso.
    await tapText(tester, 'Verdadeiro');
    await expectScreen('B14_VerdadeiroFalso');
    await tapText(tester, 'Verificar');
    await tapText(tester, 'Continuar');

    // 3 · escolha múltipla, errada: perde uma vida.
    await tapText(tester, '1964');
    await tapText(tester, 'Verificar');
    await expectScreen('B12_Errado');
    await tapText(tester, 'Continuar');

    // 4 · verdadeiro ou falso.
    await tapText(tester, 'Verdadeiro');
    await tapText(tester, 'Verificar');
    await tapText(tester, 'Continuar');

    // 5 · completar a frase (bónus).
    await tapText(tester, 'cidadãos');
    await expectScreen('B15_Completa');
    await tapText(tester, 'Verificar');
    await tapText(tester, 'Continuar');

    await expectScreen('B13_Resultado');
    await tapText(tester, 'Continuar');
    await expectScreen('H42_Guardar');

    await tapText(tester, 'Agora não, continuar sem guardar');
    expect(find.text('Trilha'), findsWidgets);
  });

  testWidgets('X03 Sem vidas', (tester) async {
    final progress = GuestProgress(
      lives: Lives(
        count: 0,
        refillFrom: testNow.subtract(const Duration(minutes: 5, seconds: 48)),
      ),
    );
    await pumpDondza(
      tester,
      AppRoutes.semVidas,
      overrides: guest(progress: progress),
    );
    await settleImages(tester);
    await expectScreen('X03_SemVidas');
  });

  testWidgets('X01 Sequência', (tester) async {
    final week = [for (var d = 14; d <= 20; d++) DateTime(2026, 12, d)];
    final progress = GuestProgress(
      streak: Streak(days: 7, best: 7, lastDay: week.last, playedDays: week),
    );
    await pumpDondza(
      tester,
      AppRoutes.sequencia,
      overrides: guest(progress: progress),
    );
    await settleImages(tester);
    await expectScreen('X01_Sequencia');
  });
}
