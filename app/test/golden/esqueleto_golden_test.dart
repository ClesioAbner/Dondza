import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/league/data/repositorio_liga.dart';
import 'package:dondza/features/league/domain/classificacao.dart';
import 'package:dondza/features/trail/data/repositorio_trilha.dart';
import 'package:dondza/features/trail/domain/unidade_trilha.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Capturas dos skeletons (dados ainda a carregar). Não há PNG no design:
/// usam só os tokens (`surfaceContainer`, raios e `currentNodePulse`).
void main() {
  setUpAll(loadAppFonts);

  Future<void> open(
    WidgetTester tester,
    String route,
    List<Override> overrides,
  ) async {
    await pumpDondza(tester, route, overrides: [...sessao(), ...overrides]);
    await settleImages(tester);
  }

  testWidgets('R01 a carregar', (tester) async {
    await open(tester, Rotas.liga, [
      ligaProvider.overrideWith((_) => Completer<Liga>().future),
    ]);
    await expectScreen('Esqueleto_R01');
  });

  testWidgets('T01 a carregar', (tester) async {
    await open(tester, Rotas.trilha, [
      unidadesTrilhaProvider.overrideWith(
        (_) => Completer<Map<NivelTrilha, UnidadeTrilha>>().future,
      ),
    ]);
    await expectScreen('Esqueleto_T01');
  });
}
