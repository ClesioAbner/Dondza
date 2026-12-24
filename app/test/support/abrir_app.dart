/// Abre a app inteira num ecrã, para testes e capturas.
library;

import 'package:dondza/app/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'captura.dart';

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
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: DondzaApp(initialLocation: location),
    ),
  );
}

/// Tira a captura do ecrã inteiro para `test/golden/goldens/<name>.png`.
Future<void> expectScreen(String name) {
  return expectLater(
    find.byType(DondzaApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Deixa os dados de exemplo carregarem e as transições acabarem.
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
