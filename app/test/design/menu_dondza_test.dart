import 'dart:ui' show SemanticsRole, Tristate;

import 'package:dondza/design/design.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O menu flutuante (`menu-e-termos`, secção 1).
void main() {
  Future<List<Aba>> abrir(
    WidgetTester tester, {
    Aba atual = Aba.inicio,
    double largura = 393,
    double letra = 1,
    bool semMovimento = false,
  }) async {
    final escolhidas = <Aba>[];
    final tamanho = Size(largura, 852);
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
          ),
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(MenuDondza.margem),
                child: MenuDondza(
                  atual: atual,
                  foto: const ColoredBox(color: Cor.verde),
                  onEscolher: escolhidas.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return escolhidas;
  }

  SemanticsData dados(WidgetTester tester, String nome) =>
      tester.getSemantics(find.bySemanticsLabel(nome)).getSemanticsData();

  testWidgets('cinco separadores, por ordem, e qual está activo', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester, atual: Aba.progresso);
    final nomes = [for (final aba in Aba.values) aba.rotulo];
    expect(nomes, ['Início', 'Estudar', 'Progresso', 'Perfil', 'Jogar']);
    for (final nome in nomes) {
      final aba = dados(tester, nome);
      expect(aba.role, SemanticsRole.tab, reason: nome);
      expect(
        aba.flagsCollection.isSelected,
        nome == 'Progresso' ? Tristate.isTrue : Tristate.isFalse,
        reason: nome,
      );
    }
    // A ordem no ecrã (e para o leitor de ecrã): da esquerda para a direita.
    final xs = [
      for (final nome in nomes)
        tester.getCenter(find.bySemanticsLabel(nome)).dx,
    ];
    expect(xs, [...xs]..sort());
    semantica.dispose();
  });

  testWidgets('tocar num separador e no Jogar escolhe-os', (tester) async {
    final escolhidas = await abrir(tester);
    await tester.tap(find.text('Progresso'));
    await tester.tap(find.text('Jogar'));
    await tester.pumpAndSettle();
    expect(escolhidas, [Aba.progresso, Aba.jogar]);
  });

  testWidgets('a barra tem 66 de altura e o Jogar é redondo, a 10 dela', (
    tester,
  ) async {
    await abrir(tester);
    expect(tester.getSize(find.byType(MenuDondza)).height, 66);
    final jogar = tester.getRect(find.bySemanticsLabel('Jogar'));
    expect(jogar.size, const Size(66, 66));
    final perfil = tester.getRect(find.bySemanticsLabel('Perfil'));
    // O separador acaba a 6 do fim da barra; a barra, a 10 do botão.
    expect(jogar.left - perfil.right, 16);
  });

  testWidgets('o activo usa o ícone cheio e os outros o de linha', (
    tester,
  ) async {
    await abrir(tester, atual: Aba.estudar);
    Iterable<String> ficheiros() => tester
        .widgetList<SvgPicture>(find.byType(SvgPicture))
        .map((s) => (s.bytesLoader as SvgAssetLoader).assetName);
    expect(ficheiros(), contains('assets/img/menu/estudar_activo.svg'));
    expect(ficheiros(), contains('assets/img/menu/inicio.svg'));
    expect(ficheiros(), contains('assets/img/menu/jogar_botao.svg'));
    expect(ficheiros(), isNot(contains('assets/img/menu/inicio_activo.svg')));

    await abrir(tester, atual: Aba.jogar);
    await tester.pumpAndSettle();
    expect(ficheiros(), contains('assets/img/menu/jogar_botao_activo.svg'));
    expect(ficheiros(), contains('assets/img/menu/estudar.svg'));
  });

  testWidgets('os separadores têm pelo menos 48 de toque a 320', (
    tester,
  ) async {
    await abrir(tester, largura: 320);
    for (final aba in Aba.values) {
      final toque = tester.getSize(find.bySemanticsLabel(aba.rotulo));
      expect(toque.width, greaterThanOrEqualTo(Altura.toque), reason: '$aba');
      expect(toque.height, greaterThanOrEqualTo(Altura.toque), reason: '$aba');
    }
  });

  for (final largura in [320.0, 360.0, 393.0, 480.0]) {
    testWidgets('sem quebras a $largura de largura com a letra a 200 %', (
      tester,
    ) async {
      await abrir(tester, largura: largura, letra: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('o nome passa a 10,5 abaixo de 340 e cresce só até 1,2', (
    tester,
  ) async {
    await abrir(tester, largura: 320, letra: 2);
    final nome = tester.widget<Text>(find.text('Início'));
    expect(nome.style!.fontSize, 10.5);
    final escala = MediaQuery.textScalerOf(tester.element(find.text('Início')))
        .scale(10);
    expect(escala, 12);
  });

  testWidgets('com o movimento reduzido, tudo muda logo', (tester) async {
    await abrir(tester, semMovimento: true);
    await abrir(tester, atual: Aba.jogar, semMovimento: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('o espaço no fim das listas: 66 + distância ao fundo + 24', (
    tester,
  ) async {
    late double gestos;
    late double botoes;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 16)),
        child: Builder(
          builder: (context) {
            gestos = MenuDondza.espacoFim(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 48)),
        child: Builder(
          builder: (context) {
            botoes = MenuDondza.espacoFim(context);
            return const SizedBox();
          },
        ),
      ),
    );
    // Com gestos, o menu fica a 24 do fundo; com três botões, a 48 + 4.
    expect(gestos, 66 + 24 + 24);
    expect(botoes, 66 + 52 + 24);
  });
}
