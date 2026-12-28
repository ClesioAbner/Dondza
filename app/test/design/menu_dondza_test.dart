import 'dart:ui' show Tristate;

import 'package:dondza/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O menu de baixo (`actualizacao-fluxo → 7-menu`).
void main() {
  Future<List<Aba>> abrir(
    WidgetTester tester, {
    Aba atual = Aba.inicio,
    Size tamanho = const Size(393, 852),
    double letra = 1,
    bool semMovimento = false,
  }) async {
    final escolhidas = <Aba>[];
    tester.view
      ..physicalSize = tamanho
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: tamanho,
            textScaler: TextScaler.linear(letra),
            disableAnimations: semMovimento,
            padding: const EdgeInsets.only(bottom: 24),
          ),
          child: Scaffold(
            bottomNavigationBar: MenuDondza(
              atual: atual,
              foto: const ColoredBox(color: Cor.verde),
              onEscolher: escolhidas.add,
            ),
          ),
        ),
      ),
    );
    return escolhidas;
  }

  testWidgets('tem os 5 separadores e diz qual está escolhido', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester, atual: Aba.jogar);
    for (final aba in Aba.values) {
      expect(find.semantics.byLabel(aba.rotulo), findsOne, reason: aba.rotulo);
    }
    final jogar = tester.getSemantics(find.bySemanticsLabel('Jogar'));
    expect(
      jogar.getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    final inicio = tester.getSemantics(find.bySemanticsLabel('Início'));
    expect(
      inicio.getSemanticsData().flagsCollection.isSelected,
      Tristate.isFalse,
    );
    semantica.dispose();
  });

  testWidgets('tocar num separador escolhe-o', (tester) async {
    final escolhidas = await abrir(tester);
    await tester.tap(find.text('Progresso'));
    await tester.tap(find.text('Perfil'));
    expect(escolhidas, [Aba.progresso, Aba.perfil]);
  });

  testWidgets('o activo usa o ícone cheio e os outros o de linha', (
    tester,
  ) async {
    await abrir(tester, atual: Aba.estudar);
    Iterable<String> ficheiros() =>
        tester.widgetList<Imagem>(find.byType(Imagem)).map((i) => i.ficheiro);
    expect(ficheiros(), contains('menu/estudar_activo.svg'));
    expect(ficheiros(), contains('menu/inicio.svg'));
    expect(ficheiros(), isNot(contains('menu/inicio_activo.svg')));
  });

  testWidgets('70 de altura mais a área segura e a aba de 13', (tester) async {
    await abrir(tester);
    expect(
      tester.getSize(find.byType(MenuDondza)).height,
      AbaMenu.altura + Altura.menu + 24,
    );
  });

  testWidgets('os separadores têm pelo menos 48 de toque', (tester) async {
    await abrir(tester, tamanho: const Size(360, 640));
    final toque = tester.getSize(find.bySemanticsLabel('Início'));
    expect(toque.width, greaterThanOrEqualTo(Altura.toque));
    expect(toque.height, greaterThanOrEqualTo(Altura.toque));
  });

  testWidgets('sem overflow a 360 de largura com texto a 130 %', (
    tester,
  ) async {
    await abrir(tester, tamanho: const Size(360, 640), letra: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('com o movimento reduzido, a aba muda logo', (tester) async {
    await abrir(tester, semMovimento: true);
    await abrir(tester, atual: Aba.perfil, semMovimento: true);
    // Sem animação, nada fica à espera de mais imagens.
    expect(tester.hasRunningAnimations, isFalse);
  });
}
