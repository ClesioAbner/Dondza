import 'dart:convert';
import 'dart:io';

import 'package:dondza/design/design.dart';
import 'package:dondza/features/legal/documento_legal.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os textos legais: o que a app lê de `textos.json` e de `creditos.html`,
/// e as páginas da internet (`paginas/legal/`), que têm de dizer o mesmo.
void main() {
  final json = (jsonDecode(
    File(TextoLegal.ficheiroTextos).readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();
  final textos = {
    for (final t in json) t['id']! as String: DocumentoLegal.doJson(t),
  };

  String pagina(String nome) =>
      File('../paginas/legal/$nome.html').readAsStringSync();

  /// O texto de uma página como se lê: sem estilo nem marcas, os espaços
  /// por preencher entre `[ ]`. A quebra vale `<br>` ou `<br />` (como o
  /// Prettier a escreve).
  String lida(String html) => html
      .replaceAll(RegExp(r'<style>.*?</style>', dotAll: true), '')
      .replaceAll(RegExp(r'<br\s*/?>'), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// Uma frase do JSON como se lê.
  String frase(String texto) => texto
      .replaceAllMapped(RegExp(r'\[\[([^\]]*)\]\]'), (m) => '[${m[1]}]')
      .replaceAll('*', '')
      .replaceAll(RegExp(r'<br\s*/?>'), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  group('textos.json', () {
    test('tem os quatro textos dos cartões, pela ordem', () {
      expect(textos.keys, [for (final t in TextoLegal.comCapa) t.nome]);
    });

    test('cada texto tem capa, o que mais importa e pontos com blocos', () {
      for (final MapEntry(key: id, value: texto) in textos.entries) {
        expect(texto.titulo, isNotEmpty, reason: id);
        expect(texto.dondo, isNotNull, reason: id);
        expect(File(texto.dondo!).existsSync(), isTrue, reason: texto.dondo);
        expect(texto.leSeEm, startsWith('Lê-se em '), reason: id);
        expect(texto.importa, hasLength(3), reason: id);
        expect(texto.pontos, isNotEmpty, reason: id);
        for (final ponto in texto.pontos) {
          expect(ponto.titulo, isNotEmpty, reason: id);
          expect(ponto.blocos, isNotEmpty, reason: ponto.titulo);
        }
      }
    });

    test('as cores da tabela do design', () {
      expect(textos['privacidade']!.cor, CorCapa.verde);
      expect(textos['termos']!.cor, CorCapa.menta);
      expect(textos['regras-da-comunidade']!.cor, CorCapa.laranja);
      expect(textos['encarregados']!.cor, CorCapa.escura);
    });

    test('em «importa», o que está entre asteriscos vai a marcador', () {
      final primeira = textos['privacidade']!.importa.first;
      expect(primeira.single.texto, 'Não vendemos os teus dados.');
      expect(primeira.single.marcado, isTrue);
      expect(textos['privacidade']!.importa[1].any((p) => p.marcado), isFalse);
    });

    test('os links, os <br> e os espaços por preencher', () {
      final direitos = textos['privacidade']!.pontos
          .firstWhere((p) => p.titulo == 'Os teus direitos')
          .blocos
          .whereType<BlocoLinhas>()
          .single;
      final apagar = direitos.linhas
          .firstWhere((l) => DocumentoLegal.juntar(l.nome) == 'Apagar')
          .explicacao;
      expect(
        apagar.firstWhere((p) => p.link != null).link,
        'apagar-conta.html',
      );

      final contacto = textos['privacidade']!.pontos.last.blocos.last;
      final pedacos = (contacto as BlocoTexto).pedacos;
      expect(pedacos.where((p) => p.texto == '\n'), hasLength(2));
      expect(
        pedacos.where((p) => p.porPreencher).map((p) => p.texto),
        contains('E-MAIL DE APOIO'),
      );
    });

    test('nada de SMS, Apple nem número de telefone: entra-se por e-mail', () {
      final tudo = textos.values.map((t) => t.textoTodo).join('\n');
      expect(tudo, isNot(contains('SMS')));
      expect(tudo, isNot(contains('Apple')));
      expect(tudo, isNot(contains('número')));
    });

    test('ainda é rascunho: os espaços por preencher vêem-se', () {
      expect(textos['privacidade']!.temPorPreencher, isTrue);
      expect(DocumentoLegal.juntar(textos['termos']!.vigor), '[DATA]');
    });
  });

  group('as páginas da internet dizem o mesmo que a app', () {
    for (final t in TextoLegal.comCapa) {
      test(t.nome, () {
        final texto = textos[t.nome]!;
        final html = pagina(t.nome);
        final lido = lida(html);
        final dados = json.firstWhere((j) => j['id'] == t.nome);

        expect(lido, contains(frase(dados['titulo']! as String)));
        expect(lido, contains('Em vigor desde [DATA]'));
        expect(lido, contains(texto.leSeEm));
        for (final f in (dados['importa']! as List).cast<String>()) {
          expect(lido, contains(frase(f)), reason: f);
        }
        expect(
          RegExp('<section').allMatches(html).length,
          texto.pontos.length,
          reason: 'o número de pontos',
        );
        for (final ponto
            in (dados['pontos']! as List).cast<Map<String, Object?>>()) {
          expect(lido, contains(ponto['titulo']! as String), reason: t.nome);
          for (final bloco
              in (ponto['blocos']! as List).cast<List<Object?>>()) {
            final frases = switch (bloco) {
              [_, final String texto] => [texto],
              ['linhas', final List<Object?> linhas] => [
                for (final l in linhas.cast<List<Object?>>())
                  ...l.cast<String>(),
              ],
              [_, final List<Object?> lista] => lista.cast<String>(),
              _ => const <String>[],
            };
            for (final f in frases) {
              expect(lido, contains(frase(f)), reason: f);
            }
          }
        }
      });
    }

    test('os Créditos da app são a página da internet', () {
      expect(
        File(TextoLegal.ficheiroCreditos).readAsStringSync(),
        pagina('creditos'),
      );
    });

    test('a página de apagar a conta não fala de número nem de SMS', () {
      final lido = lida(pagina('apagar-conta'));
      expect(lido, isNot(contains('número')));
      expect(lido, isNot(contains('SMS')));
    });
  });

  group('Créditos', () {
    final creditos = DocumentoLegal.doHtml(pagina('creditos'));

    test('título, data e as partes da página, sem números nem Dondo', () {
      expect(creditos.titulo, 'Créditos e licenças');
      expect(DocumentoLegal.juntar(creditos.vigor), '[DATA]');
      expect(creditos.numerado, isFalse);
      expect(creditos.dondo, isNull);
      expect(creditos.cor, CorCapa.menta);
      expect(
        [for (final p in creditos.pontos) p.titulo],
        [
          'Desenhos',
          'Lugares da Volta ao mundo',
          'Bandeiras',
          'Letra',
          'Programas',
        ],
      );
    });

    test('a letra é a Nunito e as bandeiras têm a atribuição', () {
      expect(creditos.textoTodo, contains('Nunito'));
      expect(creditos.textoTodo, contains('flag-icons'));
      expect(creditos.textoTodo, isNot(contains('Inter,')));
    });
  });
}
