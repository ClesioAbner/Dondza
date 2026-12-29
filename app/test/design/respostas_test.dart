import 'package:dondza/design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> mostrar(WidgetTester tester, Widget filho) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 353, child: filho)),
    ),
  );

  const opcoes = ['24', '124', '122', '144'];

  testWidgets('escolher diz a letra, o texto e o estado', (tester) async {
    final semantica = tester.ensureSemantics();
    int? escolhida;
    await mostrar(
      tester,
      Respostas(
        opcoes: opcoes,
        estados: const [
          EstadoOpcao.normal,
          EstadoOpcao.normal,
          EstadoOpcao.normal,
          EstadoOpcao.escolhida,
        ],
        onEscolher: (i) => escolhida = i,
      ),
    );
    expect(find.text('A'), findsOneWidget);
    expect(find.bySemanticsLabel('D, 144, escolhida'), findsOneWidget);
    await tester.tap(find.text('124'));
    expect(escolhida, 1);
    // Cada linha tem pelo menos 48 de alvo.
    expect(tester.getSize(find.byType(Tocavel).first).height, greaterThan(48));
    semantica.dispose();
  });

  testWidgets('corrigida: certa e errada por palavras, as outras apagadas', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await mostrar(
      tester,
      const Respostas(
        opcoes: opcoes,
        estados: [
          EstadoOpcao.errada,
          EstadoOpcao.normal,
          EstadoOpcao.normal,
          EstadoOpcao.certa,
        ],
        onEscolher: null,
      ),
    );
    expect(find.bySemanticsLabel('A, 24, errada'), findsOneWidget);
    expect(find.bySemanticsLabel('D, 144, certa'), findsOneWidget);
    final apagadas = tester.widgetList<Opacity>(find.byType(Opacity));
    expect([for (final o in apagadas) o.opacity], [1, 0.45, 0.45, 1]);
    semantica.dispose();
  });

  testWidgets('uma resposta longa cresce até 3 linhas', (tester) async {
    await mostrar(
      tester,
      Respostas(
        opcoes: ['Uma resposta muito longa ' * 8, 'b'],
        estados: const [EstadoOpcao.normal, EstadoOpcao.normal],
        onEscolher: (_) {},
      ),
    );
    final texto = tester.widget<Text>(
      find.textContaining('Uma resposta muito longa'),
    );
    expect(texto.maxLines, 3);
    expect(tester.takeException(), isNull);
  });
}
