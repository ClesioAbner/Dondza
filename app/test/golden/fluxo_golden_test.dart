// Capturas dos ecrãs do fluxo novo, para comparar com
// `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png` (393 × 852, com 40 dp de
// barra de estado e 20 dp de barra de gestos).
import 'package:dondza/app/rotas.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// A barra de gestos dos PNG do fluxo.
const _gestos = 20.0;

/// Abre [rota] e tira a captura [nome]. Os testes do Flutter desenham as
/// sombras sem desfoque; aqui ligam-se as verdadeiras, para a captura se
/// poder comparar com o PNG.
Future<void> _capturar(WidgetTester tester, String rota, String nome) async {
  debugDisableShadows = false;
  try {
    await pumpDondza(tester, rota, overrides: sessao(), bottomInset: _gestos);
    await settleImages(tester);
    await expectScreen(nome);
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Home', (tester) => _capturar(tester, Rotas.inicio, 'Home'));

  testWidgets(
    'Pergunta',
    (tester) => _capturar(tester, Rotas.jogoPergunta, 'Pergunta'),
  );

  // Os HTML não desenham a opção certa nem a errada: esta captura guarda o
  // que a app mostra depois de «Verificar» com a resposta errada.
  testWidgets('Pergunta depois de verificar', (tester) async {
    debugDisableShadows = false;
    try {
      await pumpDondza(
        tester,
        Rotas.jogoPergunta,
        overrides: sessao(),
        bottomInset: _gestos,
      );
      await esperar(tester);
      await tester.tap(find.text('x = 6'));
      await esperar(tester);
      await tester.tap(find.text('Verificar'));
      await esperar(tester);
      await expectScreen('Pergunta_verificada');
    } finally {
      debugDisableShadows = true;
    }
  });
}
