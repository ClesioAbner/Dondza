import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/perfil/perfil_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// A sessão no perfil. O Perfil, as Definições, o EditarPerfil, terminar
/// sessão e apagar a conta estão em `test/fluxo/perfil_test.dart`.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('sem sessão, abrir o Perfil mostra a capa', (tester) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao(profile: null));
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsOneWidget);
    expect(find.byType(EcraPerfil), findsNothing);
  });
}
