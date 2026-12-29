// Capturas das salas e do Duelo de bandeiras (etapa 6, parte B), para
// comparar com `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png`.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_salas.dart';
import '../support/quiz_png.dart';

void main() {
  setUpAll(loadAppFonts);

  group('salas', () {
    testWidgets(
      'Codigo_Sala',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'Codigo_Sala',
        extra: comSalas(salasTeste(abertas: true)),
        preparar: (tester) async {
          await tester.tap(find.text('Sala da turma'));
          await esperar(tester);
          await tester.tap(find.text('Entrar com código'));
          await esperar(tester);
          await tester.enterText(find.byType(EditableText), codigoPng);
          // Sem o cursor a piscar, como no PNG.
          FocusManager.instance.primaryFocus?.unfocus();
          await esperar(tester);
        },
      ),
    );

    // A tua sala com [lugares] carteiras e [sentados] pessoas (tu primeiro),
    // como nas imagens 6-sala-de-02 a 6-sala-de-10.
    List<Override> salaCom(int lugares, int sentados) => comSalas(
      RepositorioSalasFalso(
        quiz: RepositorioQuizPng(),
        chegada: Duration.zero,
        abertas: [
          Sala(
            codigo: codigoPng,
            config: const ConfigSala(),
            anfitriao: Jogador.tu,
            jogadores: [
              Jogador.tu,
              ...RepositorioSalasFalso.colegas.take(sentados - 1),
            ],
            lugares: lugares,
          ),
        ],
      ),
    );

    for (final (lugares, sentados) in [
      (2, 2),
      (4, 3),
      (6, 4),
      (8, 5),
      (10, 7),
    ]) {
      final nome = lugares == 4 ? 'Sala' : 'Sala$lugares';
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.sala(codigoPng),
          nome,
          extra: salaCom(lugares, sentados),
        ),
      );
    }

    testWidgets(
      'Jogador',
      (tester) => capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Jogador',
        extra: salaCom(4, 3),
        preparar: (tester) async {
          await tester.tap(find.text('Nelson'));
          await esperar(tester);
        },
      ),
    );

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

    // `10-batalha-de-bandeiras/2-cultura` e `3-carimbado`.
    testWidgets(
      'Duelo4_Cultura',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4_Cultura',
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(duelo4Cultura()),
          ...comCultura(const CulturaDuelo.pergunta(culturaPng)),
        ],
      ),
    );

    for (final (nome, ganhou) in [
      ('Duelo4_Carimbado', true),
      ('Duelo4_Quase', false),
    ]) {
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.jogoGrupo,
          nome,
          extra: [
            ...comSalas(salasTeste()),
            ...comJogoGrupo(duelo4Cultura()),
            ...comCultura(
              CulturaDuelo.fim((curiosidade: curiosidadePng, ganhou: ganhou)),
            ),
          ],
        ),
      );
    }

    // `4-a-nossa-bandeira`: Moçambique vem logo com a pergunta de cultura.
    testWidgets(
      'Duelo4_Mocambique',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4_Mocambique',
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(duelo4Cultura(pergunta: perguntaMocambique)),
        ],
      ),
    );
  });
}
