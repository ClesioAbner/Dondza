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

  testWidgets('o logo diz «Dondza» ao leitor de ecrã', (tester) async {
    final semantica = tester.ensureSemantics();
    await mostrar(tester, const LogoDondza());
    expect(find.bySemanticsLabel('Dondza'), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('o nome tem 0,6 do ícone e fica a 0,26 dele', (tester) async {
    await mostrar(tester, const LogoDondza(altura: 50));
    final tamanho = tester.getSize(find.byType(LogoDondza));
    // Ícone 50 + intervalo 13 + nome de 30 de altura (largura pela caixa
    // do SVG), mesmo com a letra do telemóvel a 200 %.
    expect(tamanho.height, 50);
    expect(tamanho.width, closeTo(50 + 13 + 30 * 3226.4 / 695, 0.01));
  });

  testWidgets('sem ícone, o nome tem a altura toda', (tester) async {
    await mostrar(
      tester,
      const LogoDondza(altura: 40, comIcone: false, cor: CorLogo.branco),
    );
    final tamanho = tester.getSize(find.byType(LogoDondza));
    expect(tamanho.height, 40);
    expect(tamanho.width, closeTo(40 * 3226.4 / 695, 0.01));
  });
}
