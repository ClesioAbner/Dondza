import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/perfil/perfil_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// A sessão no perfil. O Perfil, as Definições, o EditarPerfil e apagar a
/// conta do fluxo novo estão em `test/fluxo/perfil_test.dart`.
void main() {
  setUpAll(loadAppFonts);

  const ana = RepositorioContaFalso.sample;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  testWidgets('sem sessão, abrir o Perfil mostra a capa', (tester) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: null));
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsOneWidget);
    expect(find.byType(EcraPerfil), findsNothing);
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
    await tester.ensureVisible(find.text('Terminar sessão'));
    await tester.tap(find.text('Terminar sessão'));
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsOneWidget);
    expect(container(tester).read(contaProvider).signedIn, isFalse);
  });
}
