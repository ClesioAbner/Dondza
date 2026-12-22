import 'package:dondza/app/aparencia.dart';
import 'package:dondza/features/sample/amostra_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/captura.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Amostra de componentes', (tester) async {
    useDesignSurface(tester, size: const Size(393, 3400));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDondzaTheme(),
        debugShowCheckedModeBanner: false,
        home: phoneFrame(const EcraAmostra()),
      ),
    );
    await settleImages(tester);
    await expectLater(
      find.byType(EcraAmostra),
      matchesGoldenFile('goldens/amostra.png'),
    );
  });
}
