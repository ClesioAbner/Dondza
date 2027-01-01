import 'dart:async';

import 'package:dondza/core/espera_dados.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sem servidor, os dados de exemplo esperam um pouco, para os esqueletos
/// se verem; nos testes não esperam.
void main() {
  tearDown(() => EsperaDados.tempo = Duration.zero);

  test('nos testes, os dados chegam logo', () async {
    expect(EsperaDados.tempo, Duration.zero);
    expect(await comEspera(Future.value(7)), 7);
  });

  // O relógio falso do testWidgets faz passar o tempo sem esperar.
  testWidgets('na app, esperam pelo menos o tempo marcado', (tester) async {
    EsperaDados.tempo = EsperaDados.naApp;
    int? chegou;
    unawaited(comEspera(Future.value(7)).then((v) => chegou = v));
    await tester.pump(EsperaDados.naApp - const Duration(milliseconds: 1));
    expect(chegou, isNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(chegou, 7);
  });

  testWidgets('dados mais lentos do que o tempo marcado não esperam mais', (
    tester,
  ) async {
    EsperaDados.tempo = const Duration(seconds: 1);
    int? chegou;
    final lentos = Future.delayed(const Duration(seconds: 3), () => 7);
    unawaited(comEspera(lentos).then((v) => chegou = v));
    await tester.pump(const Duration(seconds: 3));
    expect(chegou, 7);
  });
}
