import 'package:dondza/app/theme.dart';
import 'package:dondza/features/sample/amostra_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/screenshot.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Amostra de componentes', (tester) async {
    useDesignSurface(tester, size: const Size(393, 3400));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDondzaTheme(),
        debugShowCheckedModeBanner: false,
        home: phoneFrame(const AmostraScreen()),
      ),
    );
    await settleImages(tester);
    await expectLater(
      find.byType(AmostraScreen),
      matchesGoldenFile('goldens/amostra.png'),
    );
  });
}
