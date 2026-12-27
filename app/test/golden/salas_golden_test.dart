// Capturas das salas e do Duelo de bandeiras (etapa 6, parte B), para
// comparar com `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png`.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_salas.dart';

void main() {
  setUpAll(loadAppFonts);

  group('salas', () {
    testWidgets(
      'CriarSala',
      (tester) => capturarFluxo(
        tester,
        Rotas.criarSala,
        'CriarSala',
        extra: comSalas(salasTeste()),
      ),
    );

    testWidgets(
      'Codigo_Sala',
      (tester) => capturarFluxo(
        tester,
        Rotas.criarSala,
        'Codigo_Sala',
        extra: comSalas(salasTeste(abertas: true)),
        preparar: (tester) async {
          await tester.tap(find.text('Entrar com código'));
          await esperar(tester);
          await tester.enterText(find.byType(EditableText), codigoPng);
          // Sem o cursor a piscar, como no PNG.
          FocusManager.instance.primaryFocus?.unfocus();
          await esperar(tester);
        },
      ),
    );

    // A sala criada com o código do PNG; a Adélia e o Mário entram logo.
    Future<List<Override>> salaCriada() async {
      final salas = salasTeste();
      await salas.criar(const ConfigSala());
      return comSalas(salas);
    }

    testWidgets('Sala', (tester) async {
      final extra = await salaCriada();
      await capturarFluxo(tester, Rotas.sala(codigoPng), 'Sala', extra: extra);
    });

    testWidgets('Jogador', (tester) async {
      final extra = await salaCriada();
      await capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Jogador',
        extra: extra,
        preparar: (tester) async {
          await tester.tap(find.text('Mário'));
          await esperar(tester);
        },
      );
    });

    testWidgets(
      'Podio',
      (tester) => capturarFluxo(
        tester,
        Rotas.podio,
        'Podio',
        extra: [...comSalas(salasTeste()), ...comJogoGrupo(podioPng())],
      ),
    );

    testWidgets(
      'Duelo4',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4',
        extra: [...comSalas(salasTeste()), ...comJogoGrupo(duelo4Png())],
      ),
    );
  });
}
