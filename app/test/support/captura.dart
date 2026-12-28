/// Ajuda para gerar capturas dos ecrãs e compará-las com
/// `dondza-design/screenshots/*.png`.
///
/// Os ecrãs são desenhados a 393 × 852 dp (o tamanho do design) com 40 dp de
/// barra de estado, a fonte Nunito real e as imagens já carregadas. O
/// movimento fica reduzido, para a captura mostrar o estado final.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tamanho do ecrã de referência.
const designSize = Size(393, 852);

/// Carrega a Nunito (os testes usam por omissão uma fonte de blocos).
Future<void> loadAppFonts() async {
  final loader = FontLoader('Nunito');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
  }
  await loader.load();
}

/// Prepara a superfície de teste com o tamanho do design (2× de densidade).
///
/// [bottomInset] é a barra de gestos do sistema: os PNG do fluxo novo têm
/// 20 dp em baixo; os de `dondza-design` não têm nenhuma.
void useDesignSurface(
  WidgetTester tester, {
  Size size = designSize,
  double bottomInset = 0,
}) {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = FakeViewPadding(top: 40 * 2, bottom: bottomInset * 2);
  addTearDown(tester.view.reset);
}

/// Envolve [child] como se estivesse num telemóvel: barra de estado de
/// 40 dp e movimento reduzido.
Widget phoneFrame(Widget child) {
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child,
    ),
  );
}

/// Espera que as imagens e os SVG fiquem prontos e desenha o fotograma final.
Future<void> settleImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        final image = (element.widget as Image).image;
        await precacheImage(image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    // Os ícones SVG também são lidos de forma assíncrona.
    await tester.pump(const Duration(seconds: 2));
  }
}
