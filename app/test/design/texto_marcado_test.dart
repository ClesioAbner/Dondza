import 'package:dondza/design/design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O marcador dos textos legais (um traço de caneta por trás da metade de
/// baixo das letras, linha a linha) e o título em linhas equilibradas.
void main() {
  Future<void> abrir(
    WidgetTester tester,
    Widget filho, {
    double largura = 200,
    bool escuro = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: temaDondza(escuro ? CoresDondza.escuro : CoresDondza.claro),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: largura, child: filho),
          ),
        ),
      ),
    );
  }

  group('TextoMarcado', () {
    const frase = 'Não pedimos a tua localização nem os teus contactos.';

    testWidgets('a marcador numa frase de duas linhas: um traço por linha', (
      tester,
    ) async {
      await abrir(tester, const TextoMarcado([Pedaco(frase, marcado: true)]));
      final paragrafo = tester.renderObject<RenderParagraph>(
        find.byType(RichText),
      );
      final caixas = paragrafo.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: frase.length),
      );
      expect({for (final c in caixas) c.top}, hasLength(greaterThan(1)));
      expect(
        find.byType(TextoMarcado),
        paints
          ..rect(color: CoresLegal.claro.marcador)
          ..rect(color: CoresLegal.claro.marcador),
      );
    });

    testWidgets('o traço fica na metade de baixo das letras, não é caixa', (
      tester,
    ) async {
      await abrir(tester, const TextoMarcado([Pedaco('Curto', marcado: true)]));
      final altura = tester.getSize(find.byType(RichText)).height;
      expect(
        find.byType(TextoMarcado),
        paints..something((metodo, argumentos) {
          if (metodo != #drawRect) return false;
          final traco = argumentos.first as Rect;
          return traco.top > altura * 0.4 &&
              traco.bottom <= altura &&
              traco.height < altura * 0.5;
        }),
      );
    });

    testWidgets('sem asteriscos, sem traço', (tester) async {
      await abrir(tester, const TextoMarcado([Pedaco(frase)]));
      expect(find.byType(TextoMarcado), isNot(paints..rect()));
    });

    testWidgets('no escuro, o traço é castanho', (tester) async {
      await abrir(
        tester,
        const TextoMarcado([Pedaco('Curto', marcado: true)]),
        escuro: true,
      );
      expect(
        find.byType(TextoMarcado),
        paints..rect(color: CoresLegal.escuro.marcador),
      );
    });

    testWidgets('os espaços por preencher mostram-se entre [ ]', (
      tester,
    ) async {
      await abrir(
        tester,
        const TextoMarcado([
          Pedaco('Escreve para '),
          Pedaco('E-MAIL DE APOIO', porPreencher: true),
        ]),
      );
      expect(
        find.text('Escreve para [E-MAIL DE APOIO]', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('tocar num link chama onLink com o endereço', (tester) async {
      final abertos = <String>[];
      await abrir(
        tester,
        TextoMarcado(const [
          Pedaco('Vê os '),
          Pedaco('termos', link: 'termos.html'),
        ], onLink: abertos.add),
        largura: 300,
      );
      await tester.tapOnText(find.textRange.ofSubstring('termos'));
      expect(abertos, ['termos.html']);
    });
  });

  group('TituloEquilibrado', () {
    Future<List<String>> linhas(
      WidgetTester tester,
      String texto,
      double largura,
    ) async {
      await abrir(
        tester,
        TituloEquilibrado(
          texto,
          estilo: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
        ),
        largura: largura,
      );
      final paragrafo = tester.renderObject<RenderParagraph>(
        find.byType(RichText),
      );
      // As palavras agrupadas pela linha onde ficam.
      final porLinha = <double, List<String>>{};
      var inicio = 0;
      for (final palavra in texto.split(' ')) {
        final caixa = paragrafo
            .getBoxesForSelection(
              TextSelection(
                baseOffset: inicio,
                extentOffset: inicio + palavra.length,
              ),
            )
            .toList();
        // Uma palavra partida teria caixas em duas linhas.
        expect({for (final c in caixa) c.top}, hasLength(1), reason: palavra);
        porLinha.putIfAbsent(caixa.first.top, () => []).add(palavra);
        inicio += palavra.length + 1;
      }
      return [for (final l in porLinha.values) l.join(' ')];
    }

    testWidgets('cabe numa linha: fica numa linha', (tester) async {
      expect(await linhas(tester, 'Termos', 300), ['Termos']);
    });

    testWidgets('duas linhas do mesmo tamanho, como no design', (tester) async {
      expect(await linhas(tester, 'Termos de uso', 240), ['Termos', 'de uso']);
    });

    testWidgets('nunca parte uma palavra a meio', (tester) async {
      final resultado = await linhas(tester, 'Para o encarregado', 260);
      expect(resultado, contains('encarregado'));
    });
  });
}
