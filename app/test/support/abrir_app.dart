/// Abre a app inteira num ecrã, para testes e capturas.
library;

import 'package:dondza/app/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'captura.dart';

/// `flutter test --dart-define=DONDZA_ESCURO=true test/golden`: o telemóvel
/// de teste fica no modo escuro (a app segue-o, como em «Automático») e as
/// capturas comparam-se com `test/golden/goldens/escuro/`.
const capturasEscuras = bool.fromEnvironment('DONDZA_ESCURO');

/// Abre a app em [location] com o tamanho do design e movimento reduzido.
Future<void> pumpDondza(
  WidgetTester tester,
  String location, {
  List<Override> overrides = const [],
  double bottomInset = 0,
}) async {
  useDesignSurface(tester, bottomInset: bottomInset);
  // O rootBundle guarda leituras de testes anteriores, feitas noutro relógio
  // falso, que nunca terminariam aqui: começa sempre do zero.
  rootBundle.clear();
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  if (capturasEscuras) {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: DondzaApp(initialLocation: location),
    ),
  );
}

/// Tira a captura do ecrã inteiro para `test/golden/goldens/<name>.png`
/// (ou `goldens/escuro/<name>.png`, com [capturasEscuras]).
Future<void> expectScreen(String name) {
  const pasta = capturasEscuras ? 'goldens/escuro' : 'goldens';
  return expectLater(
    find.byType(DondzaApp),
    matchesGoldenFile('$pasta/$name.png'),
  );
}

/// Deixa os dados de exemplo carregarem e as transições acabarem.
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
