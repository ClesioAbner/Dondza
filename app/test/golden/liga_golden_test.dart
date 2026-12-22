import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

/// Capturas da Liga (R01, C15), para comparar com
/// `dondza-design/screenshots/`. A Ana do design, com perfil.
void main() {
  setUpAll(loadAppFonts);

  Future<void> open(WidgetTester tester, String route) async {
    await pumpDondza(
      tester,
      route,
      overrides: guest(profile: RepositorioContaFalso.sample),
    );
    await settleImages(tester);
  }

  testWidgets('R01 Ranking', (tester) async {
    await open(tester, Rotas.liga);
    await expectScreen('R01_Ranking');
  });

  testWidgets('C15 Turma', (tester) async {
    await open(tester, Rotas.turma);
    await expectScreen('C15_Turma');
  });
}
