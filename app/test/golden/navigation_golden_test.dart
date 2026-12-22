import 'package:dondza/app/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/screenshot.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('A00 Splash', (tester) async {
    await pumpDondza(tester, AppRoutes.splash);
    await tester.pump(const Duration(milliseconds: 500));
    await expectScreen('A00_Splash');
  });

  testWidgets('Aba Estudo, em breve', (tester) async {
    await pumpDondza(tester, AppRoutes.estudo);
    await settleImages(tester);
    await expectScreen('nav_estudo');
  });
}
