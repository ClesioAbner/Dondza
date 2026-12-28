import 'package:dondza/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O Dondo a reagir: a pose de cada estado, o sono ao fim de 30 s sem
/// tocar e o acordar ao toque.
void main() {
  Future<void> mostrar(
    WidgetTester tester,
    EstadoDondo estado, {
    PoseDondo? pose,
    bool semMovimento = true,
  }) {
    return tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: semMovimento),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: DondoReaccao(estado, pose: pose)),
        ),
      ),
    );
  }

  String poseVista(WidgetTester tester) =>
      tester.widget<Imagem>(find.byType(Imagem)).ficheiro;

  testWidgets('cada estado tem a sua pose', (tester) async {
    for (final estado in EstadoDondo.values) {
      await mostrar(tester, estado);
      expect(poseVista(tester), estado.pose.imagem, reason: estado.name);
    }
  });

  testWidgets('a pose do JSON troca a imagem, não o estado', (tester) async {
    await mostrar(tester, EstadoDondo.explica, pose: PoseDondo.le);
    expect(poseVista(tester), PoseDondo.le.imagem);
  });

  testWidgets('30 s sem tocar adormece; um toque acorda-o', (tester) async {
    await mostrar(tester, EstadoDondo.espera);
    await tester.pump(const Duration(seconds: 29));
    expect(poseVista(tester), PoseDondo.pensa.imagem);

    await tester.pump(const Duration(seconds: 1));
    expect(poseVista(tester), PoseDondo.sono.imagem);

    await tester.tapAt(Offset.zero);
    await tester.pump();
    expect(poseVista(tester), PoseDondo.pensa.imagem);
  });

  testWidgets('um toque antes dos 30 s volta a contar', (tester) async {
    await mostrar(tester, EstadoDondo.espera);
    await tester.pump(const Duration(seconds: 20));
    await tester.tapAt(Offset.zero);
    await tester.pump(const Duration(seconds: 20));
    expect(poseVista(tester), PoseDondo.pensa.imagem);
  });

  testWidgets('com movimento, festeja a saltar e com papelinhos', (
    tester,
  ) async {
    await mostrar(tester, EstadoDondo.festeja, semMovimento: false);
    await tester.pump(const Duration(milliseconds: 400));
    final salto = tester.widget<Transform>(
      find.descendant(
        of: find.byType(DondoReaccao),
        matching: find.byType(Transform),
      ),
    );
    expect(salto.transform.getTranslation().y, lessThan(0));
    expect(
      find.descendant(
        of: find.byType(DondoReaccao),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('sem movimento fica parado na pose', (tester) async {
    await mostrar(tester, EstadoDondo.recebe);
    await tester.pump(const Duration(milliseconds: 300));
    final transformacao = tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(DondoReaccao),
            matching: find.byType(Transform),
          ),
        )
        .transform;
    expect(transformacao.isIdentity(), isTrue);
  });
}
