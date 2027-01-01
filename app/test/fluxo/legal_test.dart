import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/legal/documento_legal_screen.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:dondza/features/perfil/apagar_conta_screen.dart';
import 'package:flutter/widgets.dart'
    show AnimatedOpacity, Image, Offset, Scrollable, Size, SizedBox;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Os Termos e a Política de privacidade abrem-se antes de haver conta (na
/// página Criar conta) e depois (nas Definições).
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  /// Criar conta: as ligações ficam por baixo do botão.
  Future<void> abrirCriarConta(WidgetTester tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tocar(tester, 'Criar conta');
  }

  testWidgets(
    'sem conta, «Termos» abre o texto e voltar regressa a Criar conta',
    (tester) async {
      await abrirCriarConta(tester);
      await tocar(tester, 'Termos');
      expect(find.byType(EcraDocumentoLegal), findsOneWidget);
      expect(find.text(TextoLegal.termos.titulo), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      expect(find.byType(EcraDocumentoLegal), findsNothing);
      expect(find.text('Cria a\ntua conta'), findsOneWidget);
    },
  );

  testWidgets('sem conta, «Política de privacidade» abre o texto', (
    tester,
  ) async {
    await abrirCriarConta(tester);
    await tocar(tester, 'Política de privacidade');
    expect(find.text(TextoLegal.privacidade.titulo), findsWidgets);
  });

  testWidgets(
    'as ligações de Criar conta têm 48 de altura e nome para o leitor',
    (tester) async {
      await abrirCriarConta(tester);
      for (final texto in ['Termos', 'Política de privacidade']) {
        expect(find.bySemanticsLabel(texto), findsOneWidget, reason: texto);
        // A caixa mais perto do texto: a área de toque da ligação.
        final caixa = tester.getSize(
          find
              .ancestor(of: find.text(texto), matching: find.byType(SizedBox))
              .first,
        );
        expect(caixa.height, greaterThanOrEqualTo(48), reason: texto);
      }
    },
  );

  testWidgets('com conta, «Privacidade e termos» abre os textos', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.privacidade, overrides: sessao());
    await settleImages(tester);
    await tocar(tester, TextoLegal.termos.titulo);
    expect(find.byType(EcraDocumentoLegal), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar').first);
    await settleImages(tester);
    await tocar(tester, TextoLegal.regras.titulo);
    expect(find.byType(EcraDocumentoLegal), findsOneWidget);
  });

  group('o leitor', () {
    Future<void> abrirTexto(
      WidgetTester tester,
      TextoLegal texto, {
      double largura = 393,
    }) async {
      await pumpDondza(tester, Rotas.legal(texto), overrides: sessao());
      tester.view.physicalSize = Size(largura, 852) * 2;
      await settleImages(tester);
    }

    /// Sobe o índice um pouco e toca no ponto [titulo].
    Future<void> irPara(WidgetTester tester, String titulo) async {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await esperar(tester);
      await tester.tap(find.text(titulo).first);
      await esperar(tester);
    }

    double opacidadeDoTopo(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(EcraDocumentoLegal),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    testWidgets('tocar num ponto desce até ele; o título passa para o topo', (
      tester,
    ) async {
      await abrirTexto(tester, TextoLegal.privacidade);
      expect(opacidadeDoTopo(tester), 0);

      await tester.tap(find.text('O que guardamos').first);
      await esperar(tester);
      expect(opacidadeDoTopo(tester), 1);
      // O ponto fica logo abaixo do topo de leitura (40 + 56 + 3).
      final ponto = tester.getTopLeft(find.text('O que guardamos').last).dy;
      expect(ponto, inInclusiveRange(99, 99 + 80));
    });

    testWidgets('um link para outro texto abre-o aqui dentro', (tester) async {
      await abrirTexto(tester, TextoLegal.privacidade);
      await irPara(tester, 'Se tens menos de 18 anos');
      await tester.tapOnText(
        find.textRange.ofSubstring('Para o encarregado de educação'),
      );
      await settleImages(tester);
      expect(find.text(TextoLegal.encarregados.titulo), findsWidgets);
      expect(
        find.text('Não há conversas na app.', findRichText: true),
        findsWidgets,
      );
    });

    testWidgets('«como apagar a conta» abre o ecrã de apagar a conta', (
      tester,
    ) async {
      await abrirTexto(tester, TextoLegal.privacidade);
      await irPara(tester, 'Os teus direitos');
      await tester.tapOnText(find.textRange.ofSubstring('como apagar a conta'));
      await settleImages(tester);
      expect(find.byType(EcraApagarConta), findsOneWidget);
    });

    testWidgets('o leitor de ecrã lê o título e os pontos como títulos', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await abrirTexto(tester, TextoLegal.termos);
      expect(
        tester.getSemantics(find.text(TextoLegal.termos.titulo).first),
        isSemantics(isHeader: true),
      );
      for (final titulo in ['O que mais importa', 'Tudo, ponto por ponto']) {
        expect(
          tester.getSemantics(find.text(titulo)),
          isSemantics(isHeader: true),
          reason: titulo,
        );
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('1. A tua conta')),
        isSemantics(isHeader: true),
      );
      semantica.dispose();
    });

    testWidgets('os Créditos: mesma capa, sem Dondo nem números', (
      tester,
    ) async {
      await abrirTexto(tester, TextoLegal.creditos);
      expect(find.text('Créditos e licenças'), findsWidgets);
      expect(find.text('Tudo, ponto por ponto'), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.text('Desenhos'), findsOneWidget);
    });

    group('letra a 200 %, sem nada cortado', () {
      for (final largura in [320.0, 393.0]) {
        for (final texto in TextoLegal.values) {
          testWidgets('${texto.nome} a $largura', (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = 2;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await abrirTexto(tester, texto, largura: largura);
            expect(tester.takeException(), isNull);
          });
        }
      }
    });
  });
}
