import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:dondza/core/progress/vidas.dart';
import 'package:dondza/features/lesson/x01_sequencia_screen.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Capturas da capa, da escolha de tema e da lição, para comparar
/// com `dondza-design/screenshots/`. O fluxo é jogado com toques reais.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settleImages(tester);
  }

  testWidgets('A06 Entrada', (tester) async {
    await pumpDondza(tester, Rotas.entrada, overrides: sessao(profile: null));
    await settleImages(tester);
    await expectScreen('A06_Entrada');
  });

  // Com uma disciplina já escolhida, como no design.
  List<Override> comMatematica() =>
      sessao(progress: const ProgressoConvidado(categoryId: 'matematica'));

  testWidgets('J02 Categoria', (tester) async {
    await pumpDondza(tester, Rotas.categorias, overrides: comMatematica());
    await settleImages(tester);
    await expectScreen('J02_Categorias');
  });

  testWidgets('Lição completa: B10 → B11 → B14 → B12 → B15 → B13 → X01', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.categorias, overrides: comMatematica());
    await settleImages(tester);
    await tapText(tester, 'Começar com Matemática');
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
    // Primeira lição do dia: a sequência (X01) a seguir.
    await tapText(tester, 'Continuar');
    expect(find.byType(EcraSequencia), findsOneWidget);
  });

  testWidgets('X03 Sem vidas', (tester) async {
    final progress = ProgressoConvidado(
      lives: Vidas(
        count: 0,
        refillFrom: testNow.subtract(const Duration(minutes: 5, seconds: 48)),
      ),
    );
    await pumpDondza(
      tester,
      Rotas.semVidas,
      overrides: sessao(progress: progress),
    );
    await settleImages(tester);
    await expectScreen('X03_SemVidas');
  });

  testWidgets('X01 Sequência', (tester) async {
    final week = [for (var d = 14; d <= 20; d++) DateTime(2026, 12, d)];
    final progress = ProgressoConvidado(
      streak: Sequencia(days: 7, best: 7, lastDay: week.last, playedDays: week),
    );
    await pumpDondza(
      tester,
      Rotas.sequencia,
      overrides: sessao(progress: progress),
    );
    await settleImages(tester);
    await expectScreen('X01_Sequencia');
  });
}
