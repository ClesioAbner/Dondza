import 'package:dondza/design/design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O toque do leitor de ecrã (TalkBack) em todos os botões da app.
void main() {
  Future<SemanticsData> semantica(WidgetTester tester, Tocavel tocavel) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: tocavel)));
    final texto = tocavel.rotulo ?? 'Olá';
    return tester.getSemantics(find.bySemanticsLabel(texto)).getSemanticsData();
  }

  testWidgets('com rótulo, o leitor de ecrã consegue carregar', (tester) async {
    final semanticaLigada = tester.ensureSemantics();
    var toques = 0;
    final dados = await semantica(
      tester,
      Tocavel(
        rotulo: 'Voltar',
        onTap: () => toques++,
        child: const SizedBox(width: 48, height: 48),
      ),
    );
    expect(dados.hasAction(SemanticsAction.tap), isTrue);
    expect(dados.flagsCollection.isButton, isTrue);

    tester.semantics.tap(find.semantics.byLabel('Voltar'));
    expect(toques, 1);
    semanticaLigada.dispose();
  });

  testWidgets('sem rótulo, lê o texto de dentro e também carrega', (
    tester,
  ) async {
    final semanticaLigada = tester.ensureSemantics();
    final dados = await semantica(
      tester,
      Tocavel(onTap: () {}, child: const Text('Olá')),
    );
    expect(dados.hasAction(SemanticsAction.tap), isTrue);
    semanticaLigada.dispose();
  });

  testWidgets('desligado, não tem a acção de tocar', (tester) async {
    final semanticaLigada = tester.ensureSemantics();
    final dados = await semantica(
      tester,
      const Tocavel(
        rotulo: 'Voltar',
        onTap: null,
        child: SizedBox(width: 48, height: 48),
      ),
    );
    expect(dados.hasAction(SemanticsAction.tap), isFalse);
    semanticaLigada.dispose();
  });
}
