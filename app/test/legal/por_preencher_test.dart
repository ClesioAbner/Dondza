import 'dart:convert';
import 'dart:io';

import 'package:dondza/core/apoio.dart';
import 'package:dondza/features/legal/agradecimentos.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os espaços por preencher dos textos legais (`[[ASSIM]]` no JSON,
/// `<mark>` nas páginas) têm de estar preenchidos antes de a app ir para a
/// loja. Corre com `flutter test --dart-define=DONDZA_PRODUCAO=true`; nos
/// testes de todos os dias fica de fora (os textos ainda são rascunhos).
void main() {
  const producao = bool.fromEnvironment('DONDZA_PRODUCAO');
  const porPreencher = producao ? false : 'só na versão de produção';

  test('textos.json não tem [[ ]] por preencher', () {
    final json = File(TextoLegal.ficheiroTextos).readAsStringSync();
    expect(
      RegExp(r'\[\[[^\]]*\]\]').allMatches(json).map((m) => m[0]).toSet(),
      isEmpty,
    );
  }, skip: porPreencher);

  test('as páginas não têm <mark> por preencher', () {
    final paginas = [
      File(TextoLegal.ficheiroCreditos),
      ...Directory('../paginas/legal')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.html')),
    ];
    for (final pagina in paginas) {
      expect(
        pagina.readAsStringSync(),
        isNot(contains('<mark>')),
        reason: pagina.path,
      );
    }
  }, skip: porPreencher);

  test('os agradecimentos não têm nomes de exemplo entre [ ]', () {
    final texto = File(Agradecimentos.ficheiro).readAsStringSync();
    final agradecimentos = Agradecimentos.doJson(
      jsonDecode(texto) as Map<String, Object?>,
    );
    for (final grupo in agradecimentos.grupos) {
      for (final pessoa in grupo.pessoas) {
        expect(pessoa.nome, isNot(contains('[')));
        expect(pessoa.texto, isNot(contains('[')));
      }
    }
  }, skip: porPreencher);

  test('o e-mail do apoio e o prazo de apagar estão escritos', () {
    expect(Apoio.email, isNot(contains('[')));
    expect(PedidosDados.diasParaApagar, isNot(contains('[')));
  }, skip: porPreencher);
}
