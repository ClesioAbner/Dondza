import 'package:dondza/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O esqueleto a carregar: uma só «A carregar» para o leitor de ecrã, o
/// que é real continua a ler-se, e o brilho pára sem movimento.
void main() {
  Future<void> mostrar(
    WidgetTester tester,
    Widget filho, {
    bool semMovimento = true,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: temaDondza(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: semMovimento),
        child: Scaffold(body: filho),
      ),
    ),
  );

  /// A cor (ou o gradiente) da peça desenhada por [Esqueleto].
  BoxDecoration pintura(WidgetTester tester, Finder peca) =>
      tester
              .widget<Container>(
                find.descendant(of: peca, matching: find.byType(Container)),
              )
              .decoration!
          as BoxDecoration;

  testWidgets('uma só «A carregar»; o título real lê-se à parte', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await mostrar(
      tester,
      const ZonaEsqueleto(
        child: Column(
          children: [
            Text('Liga'),
            Esqueleto.linha(largura: 120),
            Esqueleto.botao(),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('A carregar'), findsOneWidget);
    expect(find.bySemanticsLabel('Liga'), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('sem movimento, a peça é de uma cor e nada anima', (
    tester,
  ) async {
    await mostrar(
      tester,
      const ZonaEsqueleto(child: Esqueleto.linha(largura: 120)),
    );
    const cores = CoresDondza.claro;
    final decoracao = pintura(tester, find.byType(Esqueleto));
    expect(decoracao.color, cores.esqueleto);
    expect(decoracao.gradient, isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('com movimento, o brilho passa', (tester) async {
    await mostrar(
      tester,
      const ZonaEsqueleto(child: Esqueleto.linha(largura: 120)),
      semMovimento: false,
    );
    expect(pintura(tester, find.byType(Esqueleto)).gradient, isNotNull);
    expect(tester.hasRunningAnimations, isTrue);
    // Fecha a zona, para o brilho parar antes do fim do teste.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('no mar do mapa, a peça vai no tom do brilho', (tester) async {
    await mostrar(
      tester,
      const ZonaEsqueleto(
        child: Esqueleto(largura: 80, altura: 80, raio: 12, realce: true),
      ),
    );
    expect(
      pintura(tester, find.byType(Esqueleto)).color,
      CoresDondza.claro.brilhoEsqueleto,
    );
  });

  test('as formas: linha e círculo com as pontas redondas', () {
    const linha = Esqueleto.linha(altura: 18);
    expect(linha.raio, 9);
    const circulo = Esqueleto.circulo(40);
    expect((circulo.largura, circulo.altura, circulo.raio), (40, 40, 20));
    const botao = Esqueleto.botao();
    expect((botao.altura, botao.raio), (Altura.botao, Raio.botao));
  });

  test('as linhas de uma lista não têm todas a mesma largura', () {
    final larguras = {for (var i = 0; i < 6; i++) Esqueleto.larguraDe(i)};
    expect(larguras.length, greaterThan(1));
    expect(Esqueleto.larguraDe(6), Esqueleto.larguraDe(0));
  });
}
