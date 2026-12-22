import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/features/account/a04_nome_screen.dart';
import 'package:dondza/features/account/a05_entrar_screen.dart';
import 'package:dondza/features/onboarding/a00_splash_screen.dart';
import 'package:dondza/features/onboarding/a06_entrada_screen.dart';
import 'package:dondza/features/trail/t04_trilha_nova_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// O caminho único: capa → A05 → número → código → trilha (ou, num
/// número novo, nome e meta antes).
void main() {
  setUpAll(loadAppFonts);

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settleImages(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText).first, text);
    await tester.pump();
  }

  bool signedIn(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)))
          .read(contaProvider)
          .signedIn;

  testWidgets('sem sessão: splash → capa → Começar → A05', (tester) async {
    await pumpDondza(tester, Rotas.splash, overrides: sessao(profile: null));
    await tester.pump(EcraSplash.duration);
    await settleImages(tester);
    expect(find.byType(EcraEntrada), findsOneWidget);

    await tap(tester, 'Começar');
    expect(find.byType(EcraEntrar), findsOneWidget);
    expect(find.text('Continuar com o número'), findsOneWidget);
  });

  testWidgets('com sessão: o splash salta a capa e abre a trilha', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.splash, overrides: sessao());
    await tester.pump(EcraSplash.duration);
    await settleImages(tester);
    expect(find.byType(EcraEntrada), findsNothing);
    expect(find.byType(EcraTrilhaNova), findsOneWidget);
  });

  testWidgets('número com conta: código e entra logo na trilha', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.entrar, overrides: sessao(profile: null));
    await settleImages(tester);
    await tap(tester, 'Continuar com o número');
    await type(tester, '841234567');
    await tap(tester, 'Receber código');
    await type(tester, '123456');
    await tap(tester, 'Entrar');
    expect(signedIn(tester), isTrue);
    expect(find.byType(EcraTrilhaNova), findsOneWidget);
  });

  testWidgets('número novo: código, nome e meta criam a conta', (tester) async {
    await pumpDondza(
      tester,
      Rotas.entrarNumero,
      overrides: sessao(profile: null),
    );
    await settleImages(tester);
    await type(tester, '821112233');
    await tap(tester, 'Receber código');
    await type(tester, '123456');
    await tap(tester, 'Entrar');
    expect(find.byType(EcraNome), findsOneWidget);
    expect(signedIn(tester), isFalse);

    // A seta ← volta ao número.
    await tester.tap(find.bySemanticsLabel('Voltar'));
    await settleImages(tester);
    expect(find.text('Qual é o teu número?'), findsOneWidget);
  });
}
