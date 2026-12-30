import 'dart:io';

import 'package:dondza/core/apoio.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os espaços a laranja dos textos legais («[DATA]», «[E-MAIL DE APOIO]»…)
/// têm de estar preenchidos antes de a app ir para a loja. Corre com
/// `flutter test --dart-define=DONDZA_PRODUCAO=true`; nos testes de todos
/// os dias fica de fora (os textos ainda são rascunhos).
void main() {
  const producao = bool.fromEnvironment('DONDZA_PRODUCAO');
  const porPreencher = producao ? false : 'só na versão de produção';

  test('os textos legais não têm espaços por preencher', () {
    for (final texto in TextoLegal.values) {
      final html = File(texto.ficheiro).readAsStringSync();
      expect(
        RegExp(r'\[[^\]]+\]').allMatches(html).map((m) => m[0]).toSet(),
        isEmpty,
        reason: texto.ficheiro,
      );
    }
  }, skip: porPreencher);

  test('o e-mail do apoio e o prazo de apagar estão escritos', () {
    expect(Apoio.email, isNot(contains('[')));
    expect(PedidosDados.diasParaApagar, isNot(contains('[')));
  }, skip: porPreencher);

  test('a página da internet tem os mesmos textos que a app', () {
    for (final texto in TextoLegal.values) {
      final daApp = File(texto.ficheiro).readAsStringSync();
      final daPagina = File('../paginas/legal/${texto.nome}.html')
          .readAsStringSync();
      expect(daPagina, daApp, reason: texto.nome);
    }
  });
}
