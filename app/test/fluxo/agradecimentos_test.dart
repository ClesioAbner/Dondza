import 'dart:convert';
import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/legal/agradecimentos.dart';
import 'package:dondza/features/legal/agradecimentos_screen.dart';
import 'package:flutter/widgets.dart' show Scrollable, Size;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Khanimambo (`7-agradecimentos`): os grupos com pessoas, o fim a negrito.
void main() {
  setUpAll(loadAppFonts);

  Agradecimentos com(List<GrupoAgradecido> grupos) => Agradecimentos(
    titulo: 'Khanimambo',
    frase: 'O Dondza fez-se com a ajuda destas pessoas.',
    grupos: grupos,
    fim: 'E tu, que estás a marrar.',
  );

  Future<void> abrir(
    WidgetTester tester, {
    Agradecimentos? agradecimentos,
    double largura = 393,
  }) async {
    await pumpDondza(
      tester,
      Rotas.agradecimentos,
      overrides: [
        ...sessao(),
        if (agradecimentos != null)
          agradecimentosProvider.overrideWith((_) async => agradecimentos),
      ],
    );
    tester.view.physicalSize = Size(largura, 852) * 2;
    await settleImages(tester);
  }

  test('um grupo sem pessoas não aparece', () {
    final lidos = Agradecimentos.doJson(
      jsonDecode(File(Agradecimentos.ficheiro).readAsStringSync())
          as Map<String, Object?>,
    );
    expect([for (final g in lidos.grupos) g.nome], ['Quem fez']);
    expect(lidos.fim, 'E tu, que estás a marrar.');
  });

  testWidgets('a capa, o grupo com pessoas e o fim', (tester) async {
    await abrir(tester);
    expect(find.byType(EcraAgradecimentos), findsOneWidget);
    expect(find.text('Khanimambo'), findsWidgets);
    expect(find.text('Quem fez'), findsOneWidget);
    expect(find.text('Professores que reviram as perguntas'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('E tu, que estás a marrar.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('E tu, que estás a marrar.'), findsOneWidget);
  });

  testWidgets('abre-se em Privacidade e termos', (tester) async {
    await pumpDondza(tester, Rotas.privacidade, overrides: sessao());
    await settleImages(tester);
    final cartao = find.text('Khanimambo');
    await tester.ensureVisible(cartao);
    await tester.tap(cartao);
    await settleImages(tester);
    expect(find.byType(EcraAgradecimentos), findsOneWidget);
  });

  group('sem nada cortado', () {
    final comprido = com([
      const GrupoAgradecido('Quem fez', [
        PessoaAgradecida(
          'Maria da Conceição Mabjaia Nhantumbo Sitoe Cossa',
          'Teve a ideia, desenhou a app e programou-a em Maputo, à noite.',
        ),
      ]),
    ]);
    final quarenta = com([
      GrupoAgradecido('Os primeiros a experimentar', [
        for (var i = 1; i <= 40; i++)
          PessoaAgradecida('Pessoa $i', 'Jogou antes de toda a gente.'),
      ]),
    ]);

    for (final (nome, agradecimentos) in [
      ('só um grupo, nome comprido', comprido),
      ('40 pessoas', quarenta),
    ]) {
      for (final largura in [320.0, 393.0]) {
        testWidgets('$nome, a $largura, letra a 200 %', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await abrir(tester, agradecimentos: agradecimentos, largura: largura);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('40 pessoas: chega-se à última', (tester) async {
      await abrir(tester, agradecimentos: quarenta);
      await tester.scrollUntilVisible(
        find.text('Pessoa 40'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pessoa 40'), findsOneWidget);
    });
  });
}
