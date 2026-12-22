import 'package:dondza/app/rotas.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('A00 Splash', (tester) async {
    await pumpDondza(tester, Rotas.splash);
    await tester.pump(const Duration(milliseconds: 500));
    await expectScreen('A00_Splash');
  });

  testWidgets('Aba Estudo, em breve', (tester) async {
    await pumpDondza(tester, Rotas.estudo);
    await settleImages(tester);
    await expectScreen('nav_estudo');
  });
}
