import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/legal/documento_legal_screen.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Os Termos e a Política de privacidade abrem-se antes de haver conta (na
/// folha de entrar) e depois (nas Definições).
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  Future<void> abrirFolha(WidgetTester tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tocar(tester, 'Começar');
  }

  testWidgets('sem conta, «Termos» abre o texto e voltar regressa à folha', (
    tester,
  ) async {
    await abrirFolha(tester);
    await tocar(tester, 'Termos');
    expect(find.byType(EcraDocumentoLegal), findsOneWidget);
    expect(find.text(TextoLegal.termos.titulo), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await settleImages(tester);
    expect(find.byType(EcraDocumentoLegal), findsNothing);
    expect(find.text('Cria a tua conta'), findsOneWidget);
  });

  testWidgets('sem conta, «Política de privacidade» abre o texto', (
    tester,
  ) async {
    await abrirFolha(tester);
    await tocar(tester, 'Política de privacidade');
    expect(find.text(TextoLegal.privacidade.titulo), findsWidgets);
  });

  testWidgets('as ligações da folha têm 48 de altura e nome para o leitor', (
    tester,
  ) async {
    await abrirFolha(tester);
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
  });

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

  test('cada parte tem título e pelo menos um parágrafo', () {
    for (final texto in TextoLegal.values) {
      final documento = DocumentoLegal.doHtml(
        File(texto.ficheiro).readAsStringSync(),
      );
      expect(documento.seccoes, isNotEmpty, reason: texto.nome);
      for (final seccao in documento.seccoes) {
        expect(seccao.titulo, isNotEmpty);
        expect(seccao.paragrafos, isNotEmpty, reason: seccao.titulo);
      }
    }
  });
}
