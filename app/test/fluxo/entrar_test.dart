import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/objectivo.dart';
import 'package:dondza/features/conta/a_preparar_screen.dart';
import 'package:dondza/features/conta/criar_perfil_screen.dart';
import 'package:dondza/features/conta/dados_screen.dart';
import 'package:dondza/features/conta/login_screen.dart';
import 'package:dondza/features/conta/objectivo_screen.dart';
import 'package:dondza/features/conta/plano_screen.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/entrada/splash_screen.dart';
import 'package:dondza/features/entrada/walk_screen.dart';
import 'package:dondza/features/inicio/home_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Entrar e criar conta, pela ordem do fluxo: Splash → Capa → Walk → Login
/// → Número → Código → (conta nova) CriarPerfil → Objectivo → Dados →
/// APreparar → Plano → Início.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  Future<void> escrever(WidgetTester tester, String texto, {int campo = 0}) {
    return tester.enterText(find.byType(EditableText).at(campo), texto);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  testWidgets('sem sessão: splash → capa → apresentação → login', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.splash, overrides: sessao(profile: null));
    await tester.pump(EcraSplash.espera);
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsOneWidget);

    await tocar(tester, 'Começar');
    expect(find.byType(EcraWalk), findsOneWidget);
    expect(find.text('Seguinte'), findsOneWidget);
    await tocar(tester, 'Seguinte');
    await tocar(tester, 'Seguinte');
    await tocar(tester, 'Começar');
    expect(find.byType(EcraLogin), findsOneWidget);
  });

  testWidgets('«Saltar» na apresentação vai para o login', (tester) async {
    await pumpDondza(tester, Rotas.walk(1), overrides: sessao(profile: null));
    await settleImages(tester);
    await tocar(tester, 'Saltar');
    expect(find.byType(EcraLogin), findsOneWidget);
  });

  testWidgets('com sessão: o splash salta a capa e abre o Início', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.splash, overrides: sessao());
    await tester.pump(EcraSplash.espera);
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsNothing);
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('email com conta: o código entra logo no Início', (tester) async {
    await pumpDondza(tester, Rotas.login, overrides: sessao(profile: null));
    await settleImages(tester);
    await tocar(tester, 'Continuar com email');
    await escrever(tester, ' Ana.Macuacua@gmail.com');
    await tester.pump();
    await tocar(tester, 'Enviar código');
    await escrever(tester, '123456');
    await tester.pump();
    await tocar(tester, 'Confirmar');
    expect(contentor(tester).read(contaProvider).signedIn, isTrue);
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('Google com conta entra logo no Início', (tester) async {
    await pumpDondza(tester, Rotas.login, overrides: sessao(profile: null));
    await settleImages(tester);
    await tocar(tester, 'Continuar com Google');
    expect(contentor(tester).read(contaProvider).signedIn, isTrue);
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('email novo: o registo cria a conta e mostra o plano', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(profile: null));
    await settleImages(tester);
    await escrever(tester, 'tomas.cossa@gmail.com');
    await tester.pump();
    await tocar(tester, 'Enviar código');
    await escrever(tester, '123456');
    await tester.pump();
    await tocar(tester, 'Confirmar');
    expect(find.byType(EcraCriarPerfil), findsOneWidget);

    // Sem nome nem cidade não se continua.
    await tocar(tester, 'Guardar e continuar');
    expect(find.byType(EcraObjectivo), findsNothing);

    await escrever(tester, 'Tomás Cossa');
    await escrever(tester, 'Beira', campo: 2);
    await tester.pump();
    await tocar(tester, 'Guardar e continuar');
    expect(find.byType(EcraObjectivo), findsOneWidget);

    await tocar(tester, 'Competir');
    await tocar(tester, 'Seguinte');
    expect(find.byType(EcraDados), findsOneWidget);
    // Sem esperar: o APreparar segue sozinho para o Plano.
    await tester.tap(find.text('Seguinte'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(EcraAPreparar), findsOneWidget);
    expect(contentor(tester).read(contaProvider).signedIn, isFalse);

    await tester.pump(EcraAPreparar.espera);
    await settleImages(tester);
    expect(find.byType(EcraPlano), findsOneWidget);
    final perfil = contentor(tester).read(contaProvider).profile!;
    expect(perfil.name, 'Tomás Cossa');
    expect(perfil.email, 'tomas.cossa@gmail.com');
    expect(perfil.city, 'Beira');
    expect(perfil.grade, '10.ª classe');
    expect(perfil.objective, Objectivo.competir);

    await tocar(tester, 'Ir para o início');
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('sem os 6 números, «Confirmar» avisa e não entra', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(profile: null));
    await settleImages(tester);
    await escrever(tester, 'tomas.cossa@gmail.com');
    await tester.pump();
    await tocar(tester, 'Enviar código');
    await escrever(tester, '12a45');
    await tester.pump();
    await tocar(tester, 'Confirmar');
    expect(find.byType(EcraCriarPerfil), findsNothing);
    expect(find.text('Código errado. Confirma os números.'), findsOneWidget);
  });
}
