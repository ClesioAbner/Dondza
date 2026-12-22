import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

/// Capturas de «Entrar» e «Criar perfil», para comparar com
/// `dondza-design/screenshots/`. Os formulários são preenchidos a sério.
void main() {
  setUpAll(loadAppFonts);

  /// O convidado do fim da primeira lição: 40 XP e 1 dia de sequência.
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
    await pumpDondza(tester, Rotas.entrar, overrides: guest());
    await settleImages(tester);
    await expectScreen('A05_Entrar');
  });

  testWidgets('A03 Criar perfil', (tester) async {
    await pumpDondza(tester, Rotas.criarPerfil, overrides: guest());
    await settleImages(tester);
    await expectScreen('A03_CriarPerfil');
  });

  testWidgets('Entrar com o número: A07 → A08', (tester) async {
    await pumpDondza(tester, Rotas.entrarNumero, overrides: guest());
    openKeyboard(tester);
    await settleImages(tester);
    await type(tester, '841234567');
    await expectScreen('A07_EntrarNumero');

    await tapText(tester, 'Receber código');
    await type(tester, '4829');
    await expectScreen('A08_CodigoEntrar');
  });

  testWidgets('Criar perfil: A04 → H37 → A09 → H38 → T04', (tester) async {
    await pumpDondza(
      tester,
      Rotas.criarConta,
      overrides: guest(progress: afterFirstLesson),
    );
    openKeyboard(tester);
    await settleImages(tester);
    await type(tester, 'Ana Macuácua');
    await type(tester, '841234567', index: 1);
    await expectScreen('A04_Conta');

    await tapText(tester, 'Receber código');
    await type(tester, '85');
    await expectScreen('H37_Codigo');

    await type(tester, '851234');
    closeKeyboard(tester);
    await tapText(tester, 'Confirmar');
    await expectScreen('A09_Meta');

    await tapText(tester, 'Continuar');
    await expectScreen('H38_ContaCriada');

    await tapText(tester, 'Continuar a trilha');
    await expectScreen('T04_TrilhaNova');
  });
}
