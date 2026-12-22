import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/settings/repositorio_definicoes.dart';
import 'package:dondza/features/onboarding/a06_entrada_screen.dart';
import 'package:dondza/features/profile/e21_perfil_screen.dart';
import 'package:dondza/features/profile/e24_definicoes_screen.dart';
import 'package:dondza/features/profile/e28_editar_perfil_screen.dart';
import 'package:dondza/features/profile/h44_conta_apagada_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Os caminhos do perfil: abrir, editar, mudar definições e apagar a conta.
void main() {
  setUpAll(loadAppFonts);

  const ana = RepositorioContaFalso.sample;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.last);
    await tester.tap(finder.last);
    await settleImages(tester);
  }

  testWidgets('sem sessão, abrir o Perfil mostra a capa', (tester) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: null));
    await settleImages(tester);
    expect(find.byType(EcraEntrada), findsOneWidget);
    expect(find.byType(EcraPerfil), findsNothing);
  });

  testWidgets('E21 → E24 → E27 → H43 → H44 → A06 apaga a conta', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: ana));
    await settleImages(tester);
    expect(find.text('Ana Macuácua'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Definições'));
    expect(find.byType(EcraDefinicoes), findsOneWidget);
    await tap(tester, find.text('Conta e segurança'));
    await tap(tester, find.text('Apagar conta'));

    // Sem marcar «Percebo…» o botão vermelho não faz nada.
    await tap(tester, find.text('Apagar a minha conta'));
    expect(find.byType(EcraContaApagada), findsNothing);

    await tap(tester, find.textContaining('Percebo que a conta'));
    await tap(tester, find.text('Apagar a minha conta'));
    expect(find.byType(EcraContaApagada), findsOneWidget);
    expect(container(tester).read(contaProvider).signedIn, isFalse);

    await tap(tester, find.text('Voltar ao início'));
    expect(find.byType(EcraEntrada), findsOneWidget);
  });

  testWidgets('E28: mudar o nome e guardar volta ao perfil atualizado', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: ana));
    await settleImages(tester);

    await tap(tester, find.bySemanticsLabel('Editar perfil'));
    await tester.enterText(find.byType(EditableText).first, 'Ana Sitoe');
    await tester.pump();
    await tap(tester, find.text('Guardar'));

    expect(find.byType(EcraPerfil), findsOneWidget);
    expect(find.text('Ana Sitoe'), findsOneWidget);
    final profile = container(tester).read(contaProvider).profile!;
    expect(profile.name, 'Ana Sitoe');
    expect(profile.handle, 'ana.macuacua');
  });

  testWidgets('E28: sem nome não se pode guardar', (tester) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: ana));
    await settleImages(tester);
    await tap(tester, find.bySemanticsLabel('Editar perfil'));

    await tester.enterText(find.byType(EditableText).first, '  ');
    await tester.pump();
    await tap(tester, find.text('Guardar'));
    // Continua no E28 (o E21 fica montado por baixo).
    expect(find.byType(EcraEditarPerfil), findsOneWidget);
    expect(container(tester).read(contaProvider).profile!.name, ana.name);
  });

  testWidgets('E24 e E26: os interruptores mudam as definições', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.definicoes, overrides: sessao(profile: ana));
    await settleImages(tester);
    final settings = container(tester).read(definicoesProvider);
    expect(settings.sound, isTrue);

    await tap(tester, find.text('Som e vibração'));
    expect(container(tester).read(definicoesProvider).sound, isFalse);

    await tap(tester, find.text('Notificações'));
    await tap(tester, find.text('Pergunta do dia'));
    expect(
      container(tester).read(definicoesProvider).notifyDailyQuestion,
      isTrue,
    );
  });

  testWidgets('E27: terminar sessão volta à capa como convidado', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.contaSeguranca,
      overrides: sessao(profile: ana),
    );
    await settleImages(tester);
    await tap(tester, find.text('Terminar sessão'));
    expect(find.byType(EcraEntrada), findsOneWidget);
    expect(container(tester).read(contaProvider).signedIn, isFalse);
  });
}
