import 'package:dondza/app/rotas.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// A barra de estado: ícones claros nos ecrãs escuros, escuros nos outros.
/// Antes, depois da Capa ou do Perfil ficava clara no Início (invisível).
void main() {
  setUpAll(loadAppFonts);

  Brightness? icones() => SystemChrome.latestStyle?.statusBarIconBrightness;

  testWidgets('na Capa os ícones são claros', (tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(profile: null));
    await settleImages(tester);
    expect(icones(), Brightness.light);
  });

  testWidgets('no Início os ícones são escuros', (tester) async {
    await pumpDondza(tester, Rotas.inicio, overrides: sessao());
    await settleImages(tester);
    expect(icones(), Brightness.dark);
  });

  testWidgets('do Perfil para o Início, voltam a ser escuros', (tester) async {
    await pumpDondza(tester, Rotas.perfil, overrides: sessao());
    await settleImages(tester);
    expect(icones(), Brightness.light);

    await tester.tap(find.text('Início'));
    await settleImages(tester);
    expect(icones(), Brightness.dark);
  });
}
