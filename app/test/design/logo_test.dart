import 'package:dondza/design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> mostrar(WidgetTester tester, Widget filho) => tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: filho),
      ),
    ),
  );

  testWidgets('o ícone diz «Dondza» ao leitor de ecrã', (tester) async {
    final semantica = tester.ensureSemantics();
    await mostrar(tester, const IconeDondza());
    expect(find.bySemanticsLabel('Dondza'), findsOneWidget);
    expect(tester.getSize(find.byType(IconeDondza)), const Size(46, 46));
    semantica.dispose();
  });

  testWidgets('a palavra não cresce com a letra do telemóvel', (tester) async {
    await mostrar(tester, const PalavraDondza(tamanho: 40));
    final texto = tester.widget<Text>(find.text('Dondza'));
    expect(texto.textScaler, TextScaler.noScaling);
    expect(tester.getSize(find.text('Dondza')).height, 40);
  });
}
