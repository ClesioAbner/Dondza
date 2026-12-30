import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/abas/rolagem_abas.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/dados_perfil.dart';
import '../support/sessao.dart';

/// O menu flutuante na app (`menu-e-termos`, secção 1): o voltar do
/// Android, voltar ao topo, o teclado e o fim das listas.
void main() {
  setUpAll(loadAppFonts);

  /// Com passos e notas do mês, para as listas passarem por trás do menu.
  Future<void> abrir(WidgetTester tester, String rota) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        ...comPerfil(registo: registoBoletim()),
        ...comPassos(10),
      ],
    );
    await settleImages(tester);
  }

  Aba atual(WidgetTester tester) =>
      tester.widget<MenuDondza>(find.byType(MenuDondza)).atual;

  Future<void> tocar(WidgetTester tester, String nome) async {
    await tester.tap(
      find.descendant(
        of: find.byType(MenuDondza),
        matching: find.bySemanticsLabel(nome),
      ),
    );
    await settleImages(tester);
  }

  testWidgets('trocar depressa entre os cinco e voltar do Jogar', (
    tester,
  ) async {
    await abrir(tester, Rotas.inicio);
    for (final aba in [...Aba.values, Aba.inicio]) {
      await tocar(tester, aba.rotulo);
      expect(atual(tester), aba);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('voltar do Android: noutro separador vai ao Início', (
    tester,
  ) async {
    final saidas = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (chamada) async {
        saidas.add(chamada.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await abrir(tester, Rotas.estudar);
    expect(atual(tester), Aba.estudar);

    await tester.binding.handlePopRoute();
    await settleImages(tester);
    expect(atual(tester), Aba.inicio);
    expect(saidas, isNot(contains('SystemNavigator.pop')));

    // No Início, sai da app.
    await tester.binding.handlePopRoute();
    await settleImages(tester);
    expect(saidas, contains('SystemNavigator.pop'));
  });

  testWidgets('tocar no separador aberto volta ao topo da lista', (
    tester,
  ) async {
    await abrir(tester, Rotas.progresso);
    final lista = ProviderScope.containerOf(
      tester.element(find.byType(MenuDondza)),
    ).read(rolagemAbaProvider(Aba.progresso));
    expect(lista.hasClients, isTrue);
    await tester.dragFrom(const Offset(200, 650), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(lista.offset, greaterThan(0));

    await tocar(tester, 'Progresso');
    await tester.pumpAndSettle();
    expect(lista.offset, 0);
  });

  testWidgets('o último cartão sobe por completo acima do menu', (
    tester,
  ) async {
    await abrir(tester, Rotas.perfil);
    await tester.drag(find.text('Notas do mês'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final ultimo = tester.getRect(find.text('Fala connosco'));
    final menu = tester.getRect(find.byType(MenuDondza));
    expect(ultimo.bottom, lessThan(menu.top));
  });

  testWidgets('com o teclado aberto, o menu esconde-se', (tester) async {
    await abrir(tester, Rotas.inicio);
    expect(find.byType(MenuDondza), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    expect(find.byType(MenuDondza), findsNothing);
  });

  testWidgets('não aparece fora dos separadores (Definições)', (tester) async {
    await abrir(tester, Rotas.definicoes);
    expect(find.byType(MenuDondza), findsNothing);
  });
}
